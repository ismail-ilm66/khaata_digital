import 'package:equatable/equatable.dart';

enum FeedbackKind { idea, problem, other }

/// What the user sends from Send feedback (DECISIONS #182), with the few
/// facts that help read it. No account, id, amounts or names.
class FeedbackMessage extends Equatable {
  const FeedbackMessage({
    required this.kind,
    required this.text,
    required this.appVersion,
    required this.system,
    required this.language,
    required this.country,
    this.contact = '',
    this.sender = '',
  });

  final FeedbackKind kind;
  final String text;

  /// Email or WhatsApp, only if the user wants a reply.
  final String contact;
  final String appVersion;

  /// "android 15 (…)".
  final String system;

  /// The app's language and the Country setting.
  final String language;
  final String country;

  /// This install's random key, only so a sender can be blocked (#197).
  final String sender;

  @override
  List<Object?> get props => [
    sender,
    kind,
    text,
    contact,
    appVersion,
    system,
    language,
    country,
  ];
}

enum FeedbackResult {
  sent,

  /// Offline: kept on the phone, sent when it's back online.
  queued,
}

abstract interface class FeedbackSender {
  /// Sends [message]; [id] is its id on the server, known at once (also
  /// offline), so its replies can be read later (#197).
  Future<({FeedbackResult result, String id})> send(FeedbackMessage message);
}

/// A message as the feedback inbox shows it (DECISIONS #184).
class FeedbackItem extends Equatable {
  const FeedbackItem({
    required this.id,
    required this.message,
    required this.createdAt,
    this.done = false,
  });

  final String id;
  final FeedbackMessage message;

  /// Null for a moment, until the server stamps it.
  final DateTime? createdAt;

  /// Dealt with: replied to, built, or nothing to do.
  final bool done;

  @override
  List<Object?> get props => [id, message, createdAt, done];
}

/// Thrown by [FeedbackInbox.watch] when the signed-in account isn't one of
/// the admins in firestore.rules.
class NotAnAdmin implements Exception {
  const NotAnAdmin();
}

/// The team's view of what users sent: Google sign-in, then only the
/// admins named in firestore.rules may read.
abstract interface class FeedbackInbox {
  /// The signed-in Google account's email, or null.
  String? get signedInAs;

  /// Null if the user closed Google's sign-in.
  Future<String?> signIn();
  Future<void> signOut();

  /// Newest first. Errors with [NotAnAdmin] for anyone else.
  Stream<List<FeedbackItem>> watch();
  Future<void> setDone(String id, {required bool done});
  Future<void> delete(String id);
}
