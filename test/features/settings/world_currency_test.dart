import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:khaata_digital/app.dart';
import 'package:khaata_digital/core/db/app_database.dart';
import 'package:khaata_digital/core/router/routes.dart';
import 'package:khaata_digital/core/widgets/app_sheet.dart';
import 'package:khaata_digital/core/widgets/glass_nav_bar.dart';
import 'package:khaata_digital/features/settings/domain/setting_key.dart';

import '../../helpers/test_app.dart';

/// Every currency in the picker, found by name (email from Uganda, #221).
void main() {
  late AppDatabase db;
  setUp(() async => db = await setUpTestApp());

  testWidgets('search "shilling", pick KES as the home currency', (t) async {
    t.view.physicalSize = const Size(1170, 2532);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(const KharchaApp());
    await t.pumpAndSettle();
    unawaited(t.element(find.byType(GlassNavBar)).push(Routes.settings));
    await t.pumpAndSettle();

    await t.tap(find.byKey(const Key('currencyTile')));
    await t.pumpAndSettle();
    expect(find.text('Common'), findsOneWidget);
    expect(find.text('Pakistani Rupee · Rs'), findsOneWidget);

    await t.enterText(
      find.descendant(
        of: find.byType(SheetSearchField),
        matching: find.byType(TextField),
      ),
      'shilling',
    );
    await t.pumpAndSettle();
    expect(find.text('UGX'), findsOneWidget, reason: 'one of the common');
    expect(find.text('Kenyan Shilling · KSh'), findsOneWidget);
    expect(find.text('TZS'), findsOneWidget);
    expect(find.text('Pakistani Rupee · Rs'), findsNothing);

    await t.tap(find.text('KES'));
    await t.pumpAndSettle();
    expect(
      await t.runAsync(() => db.settingsDao.read(SettingKey.currencyCode)),
      'KES',
    );
  });
}
