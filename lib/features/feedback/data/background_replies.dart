import 'package:firebase_core/firebase_core.dart';

import '../../../core/firebase/app_check.dart';
import '../../../firebase_options.dart';
import '../../settings/domain/settings_repository.dart';
import 'firestore_feedback.dart';
import 'thread_store.dart';

/// The daily background check for replies (DECISIONS #197), in the
/// background isolate: Firebase starts only if there's anything to ask.
Future<void> checkRepliesInBackground(
  SettingsRepository settings,
  Future<void> Function(String reply) notify,
) async {
  final store = ThreadStore(settings);
  if ((await store.load()).isEmpty) return;
  if (Firebase.apps.isEmpty) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }
  await activateAppCheck();
  await notifyNewReplies(
    store: store,
    remote: FirestoreFeedbackThreads(),
    notify: notify,
  );
}
