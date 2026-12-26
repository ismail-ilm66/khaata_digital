import 'package:flutter/foundation.dart';

import 'preset_logos.dart';

/// Bank and wallet logos (DECISIONS #199): each one's official app icon,
/// shown on a white tile so the right account is found at a glance. Only
/// inside the app, never in the store listing. Any logo can be taken down
/// at once, without an update, by listing its preset key under `hidden`
/// in the Firestore document `config/logos` (admin panel → Bank logos).
abstract final class AccountLogos {
  /// Preset keys whose logos are taken down; the rest show.
  static final hidden = ValueNotifier<Set<String>>(const {});

  /// An account's icon beyond a preset key (#203): no logo at all, or the
  /// user's own picture (`photo:<file>`, kept with the receipts).
  static const none = 'none';
  static const _photo = 'photo:';

  static String photoKey(String fileName) => '$_photo$fileName';

  /// The picture's file name when [key] is one, else null.
  static String? photoOf(String? key) => key != null && key.startsWith(_photo)
      ? key.substring(_photo.length)
      : null;

  /// The bundled logo for [key], or null (none, or taken down).
  static String? assetFor(String key) =>
      presetLogos.contains(key) && !hidden.value.contains(key)
      ? 'assets/logos/$key.webp'
      : null;
}

/// Keeps [AccountLogos.hidden] in step with the server.
abstract interface class LogoSwitch {
  void start();
}
