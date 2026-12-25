import 'dart:convert';
import 'dart:math';

import 'package:equatable/equatable.dart';

import 'feedback.dart';

/// How a message the user sent was dealt with (DECISIONS #197).
enum Resolution { fixed, added, closed }

/// One line of a conversation after the first message.
class ThreadMessage extends Equatable {
  const ThreadMessage({required this.team, required this.text, this.at});

  /// From the Kharcha team, rather than the user.
  final bool team;
  final String text;

  /// Null until the server stamps it (sent offline).
  final DateTime? at;

  @override
  List<Object?> get props => [team, text, at];
}

/// Where a message stands on the server, as the app last read it.
class ThreadStatus extends Equatable {
  const ThreadStatus({
    this.seen = false,
    this.teamCount = 0,
    this.userCount = 0,
    this.lastUserAt,
    this.lastActivity,
    this.done = false,
    this.resolution,
  });

  factory ThreadStatus.fromJson(Map<String, dynamic> j) => ThreadStatus(
    seen: j['seen'] == true,
    teamCount: (j['teamCount'] as num?)?.toInt() ?? 0,
    userCount: (j['userCount'] as num?)?.toInt() ?? 0,
    lastUserAt: _date(j['lastUserAt']),
    lastActivity: _date(j['lastActivity']),
    done: j['done'] == true,
    resolution: Resolution.values.asNameMap()[j['resolution']],
  );

  /// A person on the team opened it.
  final bool seen;
  final int teamCount;
  final int userCount;
  final DateTime? lastUserAt;

  /// The latest of anything written, by either side.
  final DateTime? lastActivity;
  final bool done;
  final Resolution? resolution;

  Map<String, Object?> toJson() => {
    'seen': seen,
    'teamCount': teamCount,
    'userCount': userCount,
    'lastUserAt': lastUserAt?.millisecondsSinceEpoch,
    'lastActivity': lastActivity?.millisecondsSinceEpoch,
    'done': done,
    'resolution': resolution?.name,
  };

  static DateTime? _date(Object? ms) =>
      ms is num ? DateTime.fromMillisecondsSinceEpoch(ms.toInt()) : null;

  @override
  List<Object?> get props => [
    seen,
    teamCount,
    userCount,
    lastUserAt,
    lastActivity,
    done,
    resolution,
  ];
}

/// A message the user sent, as kept on the phone (the `feedback_threads`
/// setting): enough to list it offline, the server status last read, and
/// what the user has seen and been notified of.
class FeedbackThread extends Equatable {
  const FeedbackThread({
    required this.id,
    required this.kind,
    required this.text,
    required this.sentAt,
    this.status = const ThreadStatus(),
    this.seenTeam = 0,
    this.seenDone = false,
    this.notifiedTeam = 0,
    this.announcedTeam = 0,
    this.announcedDone = false,
  });

  factory FeedbackThread.fromJson(Map<String, dynamic> j) => FeedbackThread(
    id: j['id'] as String,
    kind: FeedbackKind.values.asNameMap()[j['kind']] ?? FeedbackKind.other,
    text: j['text'] as String? ?? '',
    sentAt: DateTime.fromMillisecondsSinceEpoch((j['at'] as num).toInt()),
    status: ThreadStatus.fromJson(
      (j['status'] as Map?)?.cast<String, dynamic>() ?? const {},
    ),
    seenTeam: (j['seenTeam'] as num?)?.toInt() ?? 0,
    seenDone: j['seenDone'] == true,
    notifiedTeam: (j['notifiedTeam'] as num?)?.toInt() ?? 0,
    announcedTeam: (j['announcedTeam'] as num?)?.toInt() ?? 0,
    announcedDone: j['announcedDone'] == true,
  );

  /// Replies a user may write in one conversation; the server holds to it.
  static const maxReplies = 20;

  /// The least time between two replies; the server holds to it.
  static const replyGap = Duration(seconds: 15);

  final String id;
  final FeedbackKind kind;
  final String text;
  final DateTime sentAt;
  final ThreadStatus status;

  /// Team replies the user has seen, and whether they've seen it done.
  final int seenTeam;
  final bool seenDone;

  /// Team replies a notification has already told them about.
  final int notifiedTeam;

  /// Something new from the team: a reply, or it being done.
  bool get unread => status.teamCount > seenTeam || (status.done && !seenDone);

  /// What the toast on opening the app has already told them (#197).
  final int announcedTeam;
  final bool announcedDone;

  /// New, and the toast hasn't mentioned it yet.
  bool get unannounced =>
      status.teamCount > max(seenTeam, announcedTeam) ||
      (status.done && !seenDone && !announcedDone);

  /// The toast has mentioned everything there is now.
  FeedbackThread announced() =>
      copyWith(announcedTeam: status.teamCount, announcedDone: status.done);

  bool get full => status.userCount >= maxReplies;

  /// Still worth asking the server about: active in the last 60 days,
  /// or done within the last 14.
  bool activeAt(DateTime now) {
    final last = status.lastActivity ?? sentAt;
    return now.difference(last) <
        (status.done ? const Duration(days: 14) : const Duration(days: 60));
  }

  FeedbackThread copyWith({
    ThreadStatus? status,
    int? seenTeam,
    bool? seenDone,
    int? notifiedTeam,
    int? announcedTeam,
    bool? announcedDone,
  }) => FeedbackThread(
    id: id,
    kind: kind,
    text: text,
    sentAt: sentAt,
    status: status ?? this.status,
    seenTeam: seenTeam ?? this.seenTeam,
    seenDone: seenDone ?? this.seenDone,
    notifiedTeam: notifiedTeam ?? this.notifiedTeam,
    announcedTeam: announcedTeam ?? this.announcedTeam,
    announcedDone: announcedDone ?? this.announcedDone,
  );

  /// Seen everything there is now.
  FeedbackThread read() => copyWith(
    seenTeam: status.teamCount,
    seenDone: status.done,
    notifiedTeam: max(notifiedTeam, status.teamCount),
    announcedTeam: max(announcedTeam, status.teamCount),
    announcedDone: status.done,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'kind': kind.name,
    'text': text,
    'at': sentAt.millisecondsSinceEpoch,
    'status': status.toJson(),
    'seenTeam': seenTeam,
    'seenDone': seenDone,
    'notifiedTeam': notifiedTeam,
    'announcedTeam': announcedTeam,
    'announcedDone': announcedDone,
  };

  static List<FeedbackThread> decodeAll(String stored) {
    if (stored.isEmpty) return const [];
    try {
      return [
        for (final j in jsonDecode(stored) as List)
          FeedbackThread.fromJson((j as Map).cast<String, dynamic>()),
      ];
    } catch (_) {
      return const [];
    }
  }

  static String encodeAll(List<FeedbackThread> all) =>
      jsonEncode([for (final t in all) t.toJson()]);

  @override
  List<Object?> get props => [
    id,
    kind,
    text,
    sentAt,
    status,
    seenTeam,
    seenDone,
    notifiedTeam,
    announcedTeam,
    announcedDone,
  ];
}

/// Why a new message may not go yet (DECISIONS #197): a few an hour and
/// a day are plenty, and the same words twice are a slip.
enum FeedbackHold { tooMany, duplicate }

abstract final class FeedbackLimits {
  static const perHour = 3;
  static const perDay = 8;

  /// [sent]: when this phone sent its recent messages; [lastText]: the
  /// last message's words.
  static FeedbackHold? check({
    required DateTime now,
    required List<DateTime> sent,
    required String text,
    String lastText = '',
    DateTime? lastAt,
  }) {
    int within(Duration d) => sent.where((s) => now.difference(s) < d).length;
    if (within(const Duration(hours: 1)) >= perHour ||
        within(const Duration(days: 1)) >= perDay) {
      return FeedbackHold.tooMany;
    }
    final same = _norm(text) == _norm(lastText);
    if (same &&
        lastAt != null &&
        now.difference(lastAt) < const Duration(days: 1)) {
      return FeedbackHold.duplicate;
    }
    return null;
  }

  static String _norm(String s) =>
      s.toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim();
}

/// Why a reply didn't go.
enum ReplyHold { full, tooSoon, refused, offline }

/// The reply is kept on the phone and goes when it's back online.
class ReplyQueued implements Exception {
  const ReplyQueued();
}

/// The server refused the reply: blocked, or past its limits.
class ReplyRefused implements Exception {
  const ReplyRefused();
}

/// The server side of conversations.
abstract interface class FeedbackThreads {
  /// The message's status now; null once it's been deleted.
  Future<ThreadStatus?> status(String id);

  /// The conversation after the first message, oldest first.
  Future<List<ThreadMessage>> messages(String id);

  /// Writes the user's [n]th reply (with its count, in one batch).
  Future<void> reply(String id, int n, String text);
}
