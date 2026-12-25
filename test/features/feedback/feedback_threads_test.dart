import 'package:flutter_test/flutter_test.dart';
import 'package:khaata_digital/features/feedback/data/firestore_feedback.dart';
import 'package:khaata_digital/features/feedback/data/thread_store.dart';
import 'package:khaata_digital/features/feedback/domain/feedback.dart';
import 'package:khaata_digital/features/feedback/domain/feedback_thread.dart';
import 'package:khaata_digital/features/settings/domain/setting_key.dart';
import 'package:khaata_digital/features/settings/domain/settings_repository.dart';

class _MemorySettings implements SettingsRepository {
  final Map<SettingKey, String> values = {};

  @override
  Future<String> read(SettingKey key) async => values[key] ?? key.defaultValue;

  @override
  Future<void> write(SettingKey key, String value) async => values[key] = value;

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

/// Replies to what the user sent (DECISIONS #197).
void main() {
  final now = DateTime(2026, 12, 25, 12);

  group('limits on new messages', () {
    FeedbackHold? check(List<Duration> ago, {String text = 'new'}) =>
        FeedbackLimits.check(
          now: now,
          sent: [for (final a in ago) now.subtract(a)],
          text: text,
          lastText: 'Old  Words',
          lastAt: ago.isEmpty ? null : now.subtract(ago.first),
        );

    test('three an hour, eight a day', () {
      expect(check(const [Duration(minutes: 5), Duration(minutes: 9)]), isNull);
      expect(
        check(const [
          Duration(minutes: 5),
          Duration(minutes: 9),
          Duration(minutes: 50),
        ]),
        FeedbackHold.tooMany,
      );
      expect(check([for (var h = 1; h <= 7; h++) Duration(hours: h)]), isNull);
      expect(
        check([for (var h = 1; h <= 8; h++) Duration(hours: h)]),
        FeedbackHold.tooMany,
      );
      expect(
        check([for (var h = 1; h <= 8; h++) Duration(hours: h + 20)]),
        isNull,
        reason: 'older than a day',
      );
    });

    test('the same words within a day, whatever the case and spaces', () {
      expect(
        check(const [Duration(hours: 2)], text: ' old words'),
        FeedbackHold.duplicate,
      );
      expect(check(const [Duration(hours: 30)], text: 'old words'), isNull);
    });
  });

  test('threads survive a round trip through the setting', () {
    final t = FeedbackThread(
      id: 'a',
      kind: FeedbackKind.idea,
      text: 'Dark mode',
      sentAt: now,
      status: ThreadStatus(
        seen: true,
        teamCount: 2,
        lastActivity: now,
        done: true,
        resolution: Resolution.added,
      ),
      seenTeam: 1,
    );
    final back = FeedbackThread.decodeAll(FeedbackThread.encodeAll([t]));
    expect(back.single, t);
    expect(back.single.unread, isTrue);
    expect(back.single.read().unread, isFalse);
    expect(FeedbackThread.decodeAll('not json'), isEmpty);
  });

  test('old conversations are no longer asked about', () {
    final t = FeedbackThread(
      id: 'a',
      kind: FeedbackKind.idea,
      text: 'x',
      sentAt: now.subtract(const Duration(days: 61)),
    );
    expect(t.activeAt(now), isFalse);
    final done = t.copyWith(
      status: ThreadStatus(
        done: true,
        lastActivity: now.subtract(const Duration(days: 15)),
      ),
    );
    expect(done.activeAt(now), isFalse);
  });

  group('the background check', () {
    late _MemorySettings settings;
    late ThreadStore store;
    late FakeFeedbackThreads remote;
    late List<String> notified;

    setUp(() async {
      settings = _MemorySettings();
      store = ThreadStore(settings);
      remote = FakeFeedbackThreads();
      notified = [];
      await store.save([
        FeedbackThread(
          id: 'a',
          kind: FeedbackKind.problem,
          text: 'Crash',
          sentAt: DateTime.now(),
        ),
        FeedbackThread(
          id: 'gone',
          kind: FeedbackKind.idea,
          text: 'x',
          sentAt: DateTime.now(),
        ),
      ]);
    });

    Future<void> run() => notifyNewReplies(
      store: store,
      remote: remote,
      notify: (r) async => notified.add(r),
    );

    test('one notification per new reply, never twice', () async {
      remote.statuses['gone'] = const ThreadStatus();
      await run();
      expect(notified, isEmpty);

      remote.teamReplies('a', 'Looking into it');
      await run();
      await run();
      expect(notified, ['Looking into it']);
      expect(
        (await store.load()).firstWhere((t) => t.id == 'a').unread,
        isTrue,
        reason: 'still a dot',
      );
    });

    test('a conversation the team deleted is dropped', () async {
      remote.statuses
        ..['a'] = const ThreadStatus()
        ..remove('gone');
      // The fake treats unknown ids as fresh; deleted means null.
      final deleting = _Deleting(remote, 'gone');
      await notifyNewReplies(
        store: store,
        remote: deleting,
        notify: (r) async => notified.add(r),
      );
      expect((await store.load()).map((t) => t.id), ['a']);
    });

    test('offline keeps what was known', () async {
      await notifyNewReplies(
        store: store,
        remote: _Offline(),
        notify: (r) async => notified.add(r),
      );
      expect(await store.load(), hasLength(2));
    });

    test('a reply the user already read is not notified', () async {
      remote.teamReplies('a', 'Hi');
      final read = [for (final t in await store.load()) t];
      await store.save([
        for (final t in read)
          t.id == 'a' ? t.copyWith(status: remote.statuses['a']).read() : t,
      ]);
      await run();
      expect(notified, isEmpty);
    });
  });

  test('the sender key is made once and kept', () async {
    final store = ThreadStore(_MemorySettings());
    final key = await store.sender();
    expect(key, matches(RegExp(r'^[A-Za-z0-9]{22}$')));
    expect(await store.sender(), key);
  });
}

class _Deleting implements FeedbackThreads {
  _Deleting(this._inner, this._gone);

  final FeedbackThreads _inner;
  final String _gone;

  @override
  Future<ThreadStatus?> status(String id) =>
      id == _gone ? Future.value() : _inner.status(id);

  @override
  Future<List<ThreadMessage>> messages(String id) => _inner.messages(id);

  @override
  Future<void> reply(String id, int n, String text) =>
      _inner.reply(id, n, text);
}

class _Offline implements FeedbackThreads {
  @override
  Future<ThreadStatus?> status(String id) => Future.error(Exception('offline'));

  @override
  Future<List<ThreadMessage>> messages(String id) =>
      Future.error(Exception('offline'));

  @override
  Future<void> reply(String id, int n, String text) =>
      Future.error(Exception('offline'));
}
