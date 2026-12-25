import 'dart:math';

import '../../settings/domain/setting_key.dart';
import '../../settings/domain/settings_repository.dart';
import '../domain/feedback_thread.dart';

/// The user's conversations as kept on the phone (#197). The app and the
/// background check both write it, so a save keeps the higher of what
/// each has seen and been notified of.
class ThreadStore {
  ThreadStore(this._settings);

  final SettingsRepository _settings;

  Future<List<FeedbackThread>> load() async => FeedbackThread.decodeAll(
    await _settings.read(SettingKey.feedbackThreads),
  );

  Future<void> save(List<FeedbackThread> threads) async {
    final stored = {for (final t in await load()) t.id: t};
    final merged = [
      for (final t in threads)
        if (stored[t.id] case final s?)
          t.copyWith(
            seenTeam: max(t.seenTeam, s.seenTeam),
            seenDone: t.seenDone || (s.seenDone && t.status.done),
            notifiedTeam: max(t.notifiedTeam, s.notifiedTeam),
            announcedTeam: max(t.announcedTeam, s.announcedTeam),
            announcedDone:
                t.announcedDone || (s.announcedDone && t.status.done),
          )
        else
          t,
    ];
    await _settings.write(
      SettingKey.feedbackThreads,
      FeedbackThread.encodeAll(merged),
    );
  }

  /// This install's key for its messages, made the first time.
  Future<String> sender() async {
    final key = await _settings.read(SettingKey.feedbackSender);
    if (key.isNotEmpty) return key;
    const chars =
        'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
    final r = Random.secure();
    final made = String.fromCharCodes(
      List.generate(22, (_) => chars.codeUnitAt(r.nextInt(chars.length))),
    );
    await _settings.write(SettingKey.feedbackSender, made);
    return made;
  }

  /// When recent messages were sent, for [FeedbackLimits].
  Future<List<DateTime>> sentTimes() async => [
    for (final ms in (await _settings.read(
      SettingKey.feedbackSentAt,
    )).split(','))
      if (int.tryParse(ms) case final v?)
        DateTime.fromMillisecondsSinceEpoch(v),
  ];

  Future<void> noteSent(DateTime at) async {
    final recent = [
      for (final t in await sentTimes())
        if (at.difference(t) < const Duration(days: 1)) t,
      at,
    ];
    await _settings.write(
      SettingKey.feedbackSentAt,
      recent.map((t) => t.millisecondsSinceEpoch).join(','),
    );
  }
}

/// Asks the server about every conversation still active, keeping the
/// last status for the rest (and for any that can't be reached now).
/// Conversations the team deleted are dropped.
Future<List<FeedbackThread>> refreshThreads(
  List<FeedbackThread> threads,
  FeedbackThreads remote,
  DateTime now,
) async {
  final fresh = await Future.wait([
    for (final t in threads)
      if (!t.activeAt(now))
        Future.value(t)
      else
        remote
            .status(t.id)
            .then<FeedbackThread?>(
              // Reopened: being done again later is news again.
              (s) => s == null
                  ? null
                  : t.copyWith(
                      status: s,
                      seenDone: s.done && t.seenDone,
                      announcedDone: s.done && t.announcedDone,
                    ),
              onError: (Object _) => t,
            ),
  ]);
  return fresh.whereType<FeedbackThread>().toList();
}

/// The background check (#197): any new team reply gets one notification,
/// "The Kharcha team replied", with the start of the reply.
Future<void> notifyNewReplies({
  required ThreadStore store,
  required FeedbackThreads remote,
  required Future<void> Function(String reply) notify,
  DateTime? now,
}) async {
  final threads = await refreshThreads(
    await store.load(),
    remote,
    now ?? DateTime.now(),
  );
  final updated = <FeedbackThread>[];
  for (final t in threads) {
    final told = max(t.seenTeam, t.notifiedTeam);
    if (t.status.teamCount > told) {
      final last = (await remote.messages(t.id)).lastWhere(
        (m) => m.team,
        orElse: () => const ThreadMessage(team: true, text: ''),
      );
      await notify(last.text);
      updated.add(t.copyWith(notifiedTeam: t.status.teamCount));
    } else {
      updated.add(t);
    }
  }
  await store.save(updated);
}
