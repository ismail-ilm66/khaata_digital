import 'dart:async';
import 'dart:io';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

/// Anonymous usage and crash reports (DECISIONS #153): which screens and
/// features are used, and what crashed. The only place the app talks to
/// Firebase. Never pass amounts, notes, or names of people, accounts or
/// categories — only what kind of thing happened.
/// What is reported, and the questions each answers, is in
/// docs/analytics.md (DECISIONS #196).
abstract interface class Telemetry {
  /// A screen came into view, by its route template ("/person/:id").
  void screen(String path);

  /// A sheet opened over the screen ([name] in snake_case, e.g.
  /// "add_account"): reported as a screen, so time spent in it counts
  /// for it.
  void sheet(String name);

  /// The sheet closed: time counts for the screen under it again.
  void sheetClosed();

  /// Describes this user for segmenting reports ("app_language" → "ur"):
  /// a choice or a rough size, never content. Null clears it.
  void userProperty(String name, String? value);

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
      if (isOfflinePicture(details)) return;
      unawaited(crashes.recordFlutterFatalError(details));
    };
    PlatformDispatcher.instance.onError = (error, stack) {
      unawaited(crashes.recordError(error, stack, fatal: true));
      return true;
    };
  }

  /// A picture from the internet (a promoted app's icon) that couldn't
  /// download because the phone is offline or the connection dropped.
  /// Expected, and the picture shows its letter instead, so it isn't a
  /// crash; Flutter reports it only when no picture is still waiting for
  /// it (the screen was left first). A server's error (a broken link)
  /// is still reported.
  @visibleForTesting
  static bool isOfflinePicture(FlutterErrorDetails details) =>
      details.library == 'image resource service' &&
      switch (details.exception) {
        SocketException() ||
        HttpException() ||
        HandshakeException() ||
        TimeoutException() => true,
        _ => false,
      };

  /// The route showing, to report again when a sheet over it closes.
  String? _route;

  @override
  void screen(String path) {
    _route = path;
    _quietly(
      () => _analytics.logScreenView(
        screenName: path,
        screenClass: screenClassFor(path),
      ),
    );
  }

  @override
  void sheet(String name) => _quietly(
    () => _analytics.logScreenView(
      screenName: 'sheet/$name',
      screenClass: 'Sheet: ${_words(name)}',
    ),
  );

  @override
  void sheetClosed() {
    final route = _route;
    if (route != null) screen(route);
  }

  @override
  void userProperty(String name, String? value) =>
      _quietly(() => _analytics.setUserProperty(name: name, value: value));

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

/// A readable name for a route template, shown by Analytics as the
/// screen class ("Account" for "/account/:id"), so its reports list
/// screens rather than "MainActivity".
String screenClassFor(String path) =>
    _screenNames[path] ??
    path
        .split('/')
        .where((p) => p.isNotEmpty && !p.startsWith(':'))
        .map(_words)
        .join(' · ');

const _screenNames = {
  '/home': 'Home',
  '/transactions': 'Transactions',
  '/reports': 'Reports',
  '/more': 'More',
  '/search': 'Search',
  '/accounts': 'Accounts',
  '/accounts/form': 'Account form',
  '/account/:id': 'Account',
  '/entry/:id': 'Entry',
  '/add': 'Add entry',
  '/edit/:id': 'Edit entry',
  '/to-person/:id': 'Account to person',
  '/to-account/:id': 'Person to account',
  '/entries': 'Entries list',
  '/budgets': 'Budgets',
  '/people': 'People',
  '/people/:id': 'Person',
  '/recurring': 'Recurring',
  '/to-pay': 'To pay',
  '/warranties': 'Warranties',
  '/warranties/:id': 'Warranty',
  '/messages': 'Your messages',
  '/backup': 'Backup',
  '/restore': 'Restore',
  '/import': 'Import',
  '/app-lock': 'App lock',
  '/welcome': 'Welcome',
  '/categories': 'Categories',
  '/about': 'About',
  '/settings': 'Settings',
  '/privacy': 'Privacy',
  '/feedback-inbox': 'Feedback inbox',
};

/// "add_account" or "to-pay" → "Add account" / "To pay".
String _words(String s) {
  final w = s.replaceAll(RegExp('[_-]'), ' ').trim();
  return w.isEmpty ? w : w[0].toUpperCase() + w.substring(1);
}

/// Reports nothing, and keeps what it would have sent: for tests.
@test
@LazySingleton(as: Telemetry)
class SilentTelemetry implements Telemetry {
  /// Everything reported, newest last (for tests).
  final List<String> sent = [];

  /// User properties as last set (for tests).
  final Map<String, String?> properties = {};

  @override
  void screen(String path) => sent.add('screen $path');

  @override
  void sheet(String name) => sent.add('sheet $name');

  @override
  void sheetClosed() => sent.add('sheet closed');

  @override
  void userProperty(String name, String? value) => properties[name] = value;

  @override
  void event(String name, [Map<String, Object> params = const {}]) =>
      sent.add(params.isEmpty ? name : '$name $params');

  @override
  Future<String?> installId() async => null;
}
