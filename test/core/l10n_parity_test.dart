import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:khaata_digital/core/l10n/gen/app_localizations.dart';
import 'package:khaata_digital/features/settings/presentation/cubit/locale_cubit.dart';

Set<String> _messageKeys(String path) {
  final json =
      jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;
  return json.keys.where((k) => !k.startsWith('@')).toSet();
}

void main() {
  for (final code in ['ur', 'hi', 'ne', 'bn']) {
    test('$code ARB has exactly the same message keys as English', () {
      final en = _messageKeys('lib/core/l10n/arb/app_en.arb');
      final other = _messageKeys('lib/core/l10n/arb/app_$code.arb');
      expect(other.difference(en), isEmpty, reason: 'extra keys in $code');
      expect(en.difference(other), isEmpty, reason: 'missing keys in $code');
    });
  }

  test('app supports exactly the locales LocaleCubit offers', () {
    expect(
      AppLocalizations.supportedLocales.toSet(),
      LocaleCubit.supported.toSet(),
    );
  });
}
