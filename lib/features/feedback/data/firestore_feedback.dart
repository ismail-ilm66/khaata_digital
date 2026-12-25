import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:injectable/injectable.dart';

import '../domain/feedback.dart';
import '../domain/feedback_thread.dart';

/// Feedback goes to the `feedback` collection in Firestore, answered from
/// the admin panel. The rules (firestore.rules) let the app add a message,
/// read one back by its id and reply to it (#197), nothing else.
@prod
@LazySingleton(as: FeedbackSender)
class FirestoreFeedback implements FeedbackSender {
  @override
  Future<({FeedbackResult result, String id})> send(FeedbackMessage m) async {
    final ref = FirebaseFirestore.instance.collection('feedback').doc();
    final write = ref.set({
      'kind': m.kind.name,
      'text': m.text,
      'contact': m.contact,
      'appVersion': m.appVersion,
      'system': m.system,
      'language': m.language,
      'country': m.country,
      if (m.sender.isNotEmpty) 'sender': m.sender,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return (result: await _settle(write), id: ref.id);
  }
}

/// Firestore keeps a write on the phone at once, but only completes once
/// the server has it; offline, that's whenever the phone is back. A late
/// failure then has no one to tell.
Future<FeedbackResult> _settle(Future<void> write) async {
  write.ignore();
  try {
    await write.timeout(const Duration(seconds: 6));
    return FeedbackResult.sent;
  } on Exception catch (e) {
    if (e is FirebaseException) rethrow;
    return FeedbackResult.queued;
  }
}

/// Conversations on the server (#197; docs/feedback-replies.md).
@prod
@LazySingleton(as: FeedbackThreads)
class FirestoreFeedbackThreads implements FeedbackThreads {
  CollectionReference<Map<String, dynamic>> get _feedback =>
      FirebaseFirestore.instance.collection('feedback');

  @override
  Future<ThreadStatus?> status(String id) async {
    final snap = await _feedback.doc(id).get();
    final d = snap.data();
    if (!snap.exists || d == null) return null;
    DateTime? at(String k) => (d[k] as Timestamp?)?.toDate();
    final times = [
      at('createdAt'),
      at('lastUserAt'),
      at('lastTeamAt'),
    ].whereType<DateTime>();
    return ThreadStatus(
      seen: d['status'] != null || d['seenAt'] != null,
      teamCount: (d['teamCount'] as num?)?.toInt() ?? 0,
      userCount: (d['userCount'] as num?)?.toInt() ?? 0,
      lastUserAt: at('lastUserAt'),
      lastActivity: times.isEmpty
          ? null
          : times.reduce((a, b) => a.isAfter(b) ? a : b),
      done: d['done'] == true,
      resolution: d['done'] == true
          ? Resolution.values.asNameMap()[d['resolution']]
          : null,
    );
  }

  @override
  Future<List<ThreadMessage>> messages(String id) async {
    final snap = await _feedback.doc(id).collection('messages').get();
    final all = [
      for (final m in snap.docs)
        ThreadMessage(
          team: m.data()['from'] == 'team',
          text: m.data()['text'] as String? ?? '',
          at: (m.data()['createdAt'] as Timestamp?)?.toDate(),
        ),
    ];
    // Not yet stamped (just sent) goes last.
    final far = DateTime(9999);
    all.sort((a, b) => (a.at ?? far).compareTo(b.at ?? far));
    return all;
  }

  @override
  Future<void> reply(String id, int n, String text) async {
    final parent = _feedback.doc(id);
    final batch = FirebaseFirestore.instance.batch()
      ..set(parent.collection('messages').doc('u$n'), {
        'from': 'user',
        'text': text,
        'createdAt': FieldValue.serverTimestamp(),
      })
      ..update(parent, {
        'userCount': n,
        'lastUserAt': FieldValue.serverTimestamp(),
      });
    try {
      if (await _settle(batch.commit()) == FeedbackResult.queued) {
        throw const ReplyQueued();
      }
    } on FirebaseException {
      // Blocked, or past the server's limits (firestore.rules).
      throw const ReplyRefused();
    }
  }
}

/// Keeps what would have been sent: for tests.
@test
@LazySingleton(as: FeedbackSender)
class RecordingFeedback implements FeedbackSender {
  final List<FeedbackMessage> sent = [];

  @override
  Future<({FeedbackResult result, String id})> send(
    FeedbackMessage message,
  ) async {
    sent.add(message);
    return (result: FeedbackResult.sent, id: 'f${sent.length}');
  }
}

/// Conversations in memory, where a test plays the team: for tests.
@test
@LazySingleton(as: FeedbackThreads)
class FakeFeedbackThreads implements FeedbackThreads {
  final Map<String, ThreadStatus> statuses = {};
  final Map<String, List<ThreadMessage>> threads = {};

  /// Reads of [status], to check the app doesn't ask more than it needs.
  int reads = 0;

  /// The team answers [id].
  void teamReplies(String id, String text) {
    final s = statuses[id] ?? const ThreadStatus();
    (threads[id] ??= []).add(ThreadMessage(team: true, text: text));
    statuses[id] = ThreadStatus(
      seen: true,
      teamCount: s.teamCount + 1,
      userCount: s.userCount,
      lastUserAt: s.lastUserAt,
      lastActivity: DateTime.now(),
      done: s.done,
      resolution: s.resolution,
    );
  }

  void resolve(String id, Resolution r) {
    final s = statuses[id] ?? const ThreadStatus();
    statuses[id] = ThreadStatus(
      seen: true,
      teamCount: s.teamCount,
      userCount: s.userCount,
      lastUserAt: s.lastUserAt,
      lastActivity: DateTime.now(),
      done: true,
      resolution: r,
    );
  }

  @override
  Future<ThreadStatus?> status(String id) async {
    reads++;
    return statuses.containsKey(id) ? statuses[id] : const ThreadStatus();
  }

  @override
  Future<List<ThreadMessage>> messages(String id) async =>
      List.of(threads[id] ?? const []);

  @override
  Future<void> reply(String id, int n, String text) async {
    final s = statuses[id] ?? const ThreadStatus();
    (threads[id] ??= []).add(ThreadMessage(team: false, text: text));
    statuses[id] = ThreadStatus(
      seen: s.seen,
      teamCount: s.teamCount,
      userCount: n,
      lastUserAt: DateTime.now(),
      lastActivity: DateTime.now(),
      done: s.done,
      resolution: s.resolution,
    );
  }
}
