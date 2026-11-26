import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

/// Anonymous usage and crash reports (DECISIONS #153): which screens and
/// features are used, and what crashed. The only place the app talks to
/// Firebase. Never pass amounts, notes, or names of people, accounts or
/// categories — only what kind of thing happened.
abstract interface class Telemetry {
  /// A screen came into view, by its route template ("/person/:id").
  void screen(String path);

  /// Something was done: [name] in snake_case, [params] short words or
  /// counts (e.g. `{'type': 'expense'}`).
  void event(String name, [Map<String, Object> params]);

  /// The anonymous id Firebase gives this install; null if unknown. Goes
  /// in the support report, so a user can ask for their data to be
  /// deleted.
  Future<String?> installId();
}

/// Firebase Analytics + Crashlytics. Reports are sent only from release
/// builds; a failure never reaches the user.
@prod
@LazySingleton(as: Telemetry)
class FirebaseTelemetry implements Telemetry {
  FirebaseAnalytics get _analytics => FirebaseAnalytics.instance;

  /// Turns reporting on (release builds only) and routes uncaught errors
  /// to Crashlytics. Call once, after `Firebase.initializeApp`.
  static Future<void> start() async {
    await FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(
      kReleaseMode,
    );
    final crashes = FirebaseCrashlytics.instance;
    await crashes.setCrashlyticsCollectionEnabled(kReleaseMode);
    final previous = FlutterError.onError;
    FlutterError.onError = (details) {
      previous?.call(details);
      unawaited(crashes.recordFlutterFatalError(details));
    };
    PlatformDispatcher.instance.onError = (error, stack) {
      unawaited(crashes.recordError(error, stack, fatal: true));
      return true;
    };
  }

  @override
  void screen(String path) =>
      _quietly(() => _analytics.logScreenView(screenName: path));

  @override
  void event(String name, [Map<String, Object> params = const {}]) =>
      _quietly(() => _analytics.logEvent(name: name, parameters: params));

  @override
  Future<String?> installId() async {
    try {
      return await _analytics.appInstanceId;
    } catch (_) {
      return null;
    }
  }

  static void _quietly(Future<void> Function() send) {
    unawaited(
      Future.sync(
        send,
      ).catchError((Object e) => debugPrint('Kharcha: telemetry: $e')),
    );
  }
}

/// Reports nothing, and keeps what it would have sent: for tests.
@test
@LazySingleton(as: Telemetry)
class SilentTelemetry implements Telemetry {
  /// Everything reported, newest last (for tests).
  final List<String> sent = [];

  @override
  void screen(String path) => sent.add('screen $path');

  @override
  void event(String name, [Map<String, Object> params = const {}]) =>
      sent.add(params.isEmpty ? name : '$name $params');

  @override
  Future<String?> installId() async => null;
}
