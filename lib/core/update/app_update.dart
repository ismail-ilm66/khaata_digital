import 'dart:async';
import 'dart:io';

import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:injectable/injectable.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// Whether this build is too old to keep using (DECISIONS #154).
///
/// [minimum] is Remote Config's `min_version_code`, or null when this
/// launch couldn't fetch it: offline, the app never blocks — an update
/// couldn't download anyway.
bool mustUpdate({required int build, required int? minimum}) =>
    minimum != null && build < minimum;

/// Retires old versions: asks Remote Config for the lowest build still
/// allowed, and updates through Google Play.
abstract interface class AppUpdate {
  /// True when this build is below the minimum just fetched.
  Future<bool> required();

  /// Google Play's own full-screen update; else the store page.
  Future<void> start();

  /// Google Play has a newer version that can download in the background
  /// (DECISIONS #162). False off Play and on iOS.
  Future<bool> available();

  /// Downloads it while the app is in use; true once it's ready.
  Future<bool> download();

  /// Installs the downloaded update; the app restarts.
  Future<void> install();
}

@prod
@LazySingleton(as: AppUpdate)
class PlayAppUpdate implements AppUpdate {
  static const _minimumKey = 'min_version_code';
  static final _listing = Uri.parse(
    'https://play.google.com/store/apps/details?id=com.expensetracker.kharcha',
  );

  @override
  Future<bool> required() async {
    // Only Android is published; iOS gets this once it's on the App Store.
    if (!Platform.isAndroid) return false;
    try {
      final config = FirebaseRemoteConfig.instance;
      await config.setConfigSettings(
        RemoteConfigSettings(
          fetchTimeout: const Duration(seconds: 8),
          minimumFetchInterval: const Duration(hours: 1),
        ),
      );
      await config.setDefaults(const {_minimumKey: 0});
      await config.fetchAndActivate();
      final build = int.parse((await PackageInfo.fromPlatform()).buildNumber);
      return mustUpdate(build: build, minimum: config.getInt(_minimumKey));
    } catch (e) {
      debugPrint('Kharcha: update check skipped: $e');
      return false;
    }
  }

  @override
  Future<bool> available() async {
    if (!Platform.isAndroid) return false;
    try {
      final info = await InAppUpdate.checkForUpdate();
      return info.updateAvailability == UpdateAvailability.updateAvailable &&
          info.flexibleUpdateAllowed;
    } catch (e) {
      // Not installed from Play (debug, sideloaded), or no network.
      debugPrint('Kharcha: update check unavailable: $e');
      return false;
    }
  }

  @override
  Future<bool> download() async {
    try {
      return await InAppUpdate.startFlexibleUpdate() == AppUpdateResult.success;
    } catch (e) {
      debugPrint('Kharcha: update download failed: $e');
      return false;
    }
  }

  @override
  Future<void> install() => InAppUpdate.completeFlexibleUpdate();

  @override
  Future<void> start() async {
    try {
      final info = await InAppUpdate.checkForUpdate();
      if (info.updateAvailability == UpdateAvailability.updateAvailable &&
          info.immediateUpdateAllowed) {
        // Play takes over the screen and restarts the app when done.
        await InAppUpdate.performImmediateUpdate();
        return;
      }
    } catch (e) {
      // Not installed from Play (debug, sideloaded), or Play said no.
      debugPrint('Kharcha: in-app update unavailable: $e');
    }
    await launchUrl(_listing, mode: LaunchMode.externalApplication);
  }
}

/// Never asks: tests.
@test
@LazySingleton(as: AppUpdate)
class NoAppUpdate implements AppUpdate {
  /// Set to make the app too old (tests of the gate).
  bool tooOld = false;
  int started = 0;

  /// Set to have a newer version on "Play" (tests of the offer).
  bool newer = false;
  int downloads = 0;
  int installs = 0;

  @override
  Future<bool> available() async => newer;

  @override
  Future<bool> download() async {
    downloads++;
    return true;
  }

  @override
  Future<void> install() async => installs++;

  @override
  Future<bool> required() async => tooOld;

  @override
  Future<void> start() async => started++;
}
