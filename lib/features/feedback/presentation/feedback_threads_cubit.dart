import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../core/telemetry/telemetry.dart';
import '../../settings/domain/settings_repository.dart';
import '../data/thread_store.dart';
import '../domain/feedback.dart';
import '../domain/feedback_thread.dart';
import 'dart:math';

class FeedbackThreadsState extends Equatable {
  const FeedbackThreadsState({
    this.threads = const [],
    this.messages = const {},
  });

  /// Newest first.
  final List<FeedbackThread> threads;

  /// Conversations read so far, by message id.
  final Map<String, List<ThreadMessage>> messages;

  int get unread => threads.where((t) => t.unread).length;

  /// News the toast on opening the app should mention: a reply (true),
  /// only a status change (false), or nothing (null).
  bool? get news {
    final fresh = threads.where((t) => t.unannounced);
    if (fresh.isEmpty) return null;
    return fresh.any(
      (t) => t.status.teamCount > max(t.seenTeam, t.announcedTeam),
    );
  }

  FeedbackThreadsState copyWith({
    List<FeedbackThread>? threads,
    Map<String, List<ThreadMessage>>? messages,
  }) => FeedbackThreadsState(
    threads: threads ?? this.threads,
    messages: messages ?? this.messages,
  );

  @override
  List<Object?> get props => [threads, messages];
}

/// Your messages (DECISIONS #197): what the user sent, where each stands,
/// the team's replies, and the red dot when something's new. Loaded on
/// start and refreshed when the app comes back.
@lazySingleton
class FeedbackThreadsCubit extends Cubit<FeedbackThreadsState> {
  FeedbackThreadsCubit(
    SettingsRepository settings,
    this._remote,
    this._telemetry,
  ) : _store = ThreadStore(settings),
      super(const FeedbackThreadsState());

  final ThreadStore _store;
  final FeedbackThreads _remote;
  final Telemetry _telemetry;

  List<FeedbackThread> _sorted(List<FeedbackThread> all) =>
      List.of(all)..sort((a, b) => b.sentAt.compareTo(a.sentAt));

  /// What's on the phone, then what the server says.
  Future<void> load() async {
    emit(state.copyWith(threads: _sorted(await _store.load())));
    await refresh();
  }

  Future<void> refresh() async {
    if (state.threads.isEmpty) return;
    try {
      final fresh = await refreshThreads(
        await _store.load(),
        _remote,
        DateTime.now(),
      );
      await _store.save(fresh);
      emit(state.copyWith(threads: _sorted(await _store.load())));
    } catch (_) {
      // Offline or Firebase unavailable: the last status stays.
    }
  }

  /// A new message from Send feedback.
  Future<void> sent(String id, FeedbackKind kind, String text) async {
    final now = DateTime.now();
    await _store.noteSent(now);
    final all = [
      FeedbackThread(id: id, kind: kind, text: text, sentAt: now),
      ...await _store.load(),
    ];
    await _store.save(all);
    emit(state.copyWith(threads: _sorted(all)));
  }

  /// Whether a new message with [text] may go now.
  Future<FeedbackHold?> hold(String text) async {
    final last = state.threads.isEmpty ? null : state.threads.first;
    return FeedbackLimits.check(
      now: DateTime.now(),
      sent: await _store.sentTimes(),
      text: text,
      lastText: last?.text ?? '',
      lastAt: last?.sentAt,
    );
  }

  Future<String> sender() => _store.sender();

  /// Your messages opened: everything there is now has been seen.
  Future<void> readAll() async {
    if (state.unread == 0) return;
    final read = [for (final t in state.threads) t.read()];
    await _store.save(read);
    emit(state.copyWith(threads: _sorted(read)));
  }

  /// The toast mentioned what's new; it won't again.
  Future<void> announced() async {
    if (state.news == null) return;
    final all = [for (final t in state.threads) t.announced()];
    await _store.save(all);
    emit(state.copyWith(threads: _sorted(all)));
  }

  /// Reads the conversation of [id].
  Future<void> loadMessages(String id) async {
    try {
      final list = await _remote.messages(id);
      emit(state.copyWith(messages: {...state.messages, id: list}));
    } catch (_) {}
  }

  /// The user answers [id]; null when it went (or will, once online).
  Future<ReplyHold?> reply(String id, String text) async {
    final t = state.threads.firstWhere((t) => t.id == id);
    if (t.full) return ReplyHold.full;
    final last = t.status.lastUserAt;
    if (last != null &&
        DateTime.now().difference(last) < FeedbackThread.replyGap) {
      return ReplyHold.tooSoon;
    }
    final n = t.status.userCount + 1;
    ReplyHold? result;
    try {
      await _remote.reply(id, n, text);
    } on ReplyQueued {
      result = ReplyHold.offline;
    } on ReplyRefused {
      return ReplyHold.refused;
    }
    _telemetry.event('feedback_reply_sent', {
      'kind': t.kind.name,
      'result': result == null ? 'sent' : 'queued',
    });
    final now = DateTime.now();
    final s = t.status;
    final updated = t.copyWith(
      status: ThreadStatus(
        seen: s.seen,
        teamCount: s.teamCount,
        userCount: n,
        lastUserAt: now,
        lastActivity: now,
        done: s.done,
        resolution: s.resolution,
      ),
    );
    final all = [for (final x in state.threads) x.id == id ? updated : x];
    await _store.save(all);
    emit(
      state.copyWith(
        threads: _sorted(all),
        messages: {
          ...state.messages,
          id: [...?state.messages[id], ThreadMessage(team: false, text: text)],
        },
      ),
    );
    return result;
  }
}
