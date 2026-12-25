import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter/foundation.dart';

/// Proves to Firebase that requests come from the real Kharcha app from
/// the store, not a script using the public API key (DECISIONS #197). It
/// guards feedback and replies against spam once enforcement is turned on
/// in the console (docs/feedback-replies.md). Debug builds use debug
/// tokens: the first run logs one to add under App Check → Manage debug
/// tokens.
Future<void> activateAppCheck() async {
  try {
    await FirebaseAppCheck.instance.activate(
      providerAndroid: kReleaseMode
          ? const AndroidPlayIntegrityProvider()
          : const AndroidDebugProvider(),
      providerApple: kReleaseMode
          ? const AppleAppAttestWithDeviceCheckFallbackProvider()
          : const AppleDebugProvider(),
    );
  } catch (e) {
    debugPrint('Kharcha: App Check did not start: $e');
  }
}
