import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:khaata_digital/core/widgets/logo_badge.dart';
import 'package:khaata_digital/core/widgets/tinted_badge.dart';
import 'package:khaata_digital/features/accounts/domain/account_logos.dart';
import 'package:khaata_digital/features/accounts/domain/account_presets.dart';
import 'package:khaata_digital/features/accounts/domain/account_type.dart';
import 'package:khaata_digital/features/accounts/domain/preset_logos.dart';
import 'package:khaata_digital/features/accounts/presentation/account_badge.dart';

import '../../helpers/ui.dart';

/// Bank and wallet logos (DECISIONS #199).
void main() {
  tearDown(() => AccountLogos.hidden.value = const {});

  test('every listed logo is bundled, and belongs to a preset', () {
    for (final key in presetLogos) {
      expect(File('assets/logos/$key.webp').existsSync(), isTrue, reason: key);
      expect(AccountPresets.byKey(key), isNotNull, reason: key);
    }
    final files = Directory('assets/logos')
        .listSync()
        .map((f) => f.uri.pathSegments.last.replaceAll('.webp', ''))
        .toSet();
    expect(files, presetLogos, reason: 'no stray files');
    expect(presetLogos.length, greaterThan(120));
  });

  Future<void> pump(WidgetTester t, String key) =>
      t.pumpWidget(testApp(AccountBadge(type: AccountType.bank, iconKey: key)));

  testWidgets('a bank with a logo shows it on a white tile', (t) async {
    await pump(t, 'meezan');
    expect(find.byType(LogoBadge), findsOneWidget);
    expect(find.byType(TintedBadge), findsNothing);
  });

  testWidgets('taken down from the server: initials at once', (t) async {
    await pump(t, 'meezan');
    AccountLogos.hidden.value = {'meezan'};
    await t.pump();
    expect(find.byType(LogoBadge), findsNothing);
    expect(find.text('MB'), findsOneWidget);
  });

  testWidgets('no logo: initials; custom: the type icon', (t) async {
    await pump(t, 'rafidain');
    expect(find.byType(LogoBadge), findsNothing);
    expect(find.byType(TintedBadge), findsOneWidget);
    await pump(t, 'my-own-account');
    expect(find.byType(LogoBadge), findsNothing);
  });
}
