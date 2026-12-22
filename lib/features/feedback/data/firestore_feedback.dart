import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:injectable/injectable.dart';

import '../domain/feedback.dart';

/// Feedback goes to the `feedback` collection in Firestore, read in the
/// Firebase console. The rules (firestore.rules) let the app add a
/// message and nothing else: no reading, changing or deleting.
@prod
@LazySingleton(as: FeedbackSender)
class FirestoreFeedback implements FeedbackSender {
  @override
  Future<FeedbackResult> send(FeedbackMessage m) async {
    final write = FirebaseFirestore.instance.collection('feedback').add({
      'kind': m.kind.name,
      'text': m.text,
      'contact': m.contact,
      'appVersion': m.appVersion,
      'system': m.system,
      'language': m.language,
      'country': m.country,
      'createdAt': FieldValue.serverTimestamp(),
    });
    // Firestore keeps the write on the phone at once, but only completes
    // once the server has it; offline, that's whenever the phone is back.
    // A late failure then has no one to tell.
    write.ignore();
    try {
      await write.timeout(const Duration(seconds: 6));
      return FeedbackResult.sent;
    } on Exception catch (e) {
      if (e is FirebaseException) rethrow;
      return FeedbackResult.queued;
    }
  }
}

/// Keeps what would have been sent: for tests.
@test
@LazySingleton(as: FeedbackSender)
class RecordingFeedback implements FeedbackSender {
  final List<FeedbackMessage> sent = [];

  @override
  Future<FeedbackResult> send(FeedbackMessage message) async {
    sent.add(message);
    return FeedbackResult.sent;
  }
}
