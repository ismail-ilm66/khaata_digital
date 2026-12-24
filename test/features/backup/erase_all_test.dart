import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khaata_digital/app.dart';
import 'package:khaata_digital/core/db/app_database.dart';
import 'package:khaata_digital/core/di/injection.dart';
import 'package:khaata_digital/core/money/currency.dart';
import 'package:khaata_digital/core/money/money.dart';
import 'package:khaata_digital/core/widgets/glass_nav_bar.dart';
import 'package:khaata_digital/features/categories/domain/category_seeds.dart';
import 'package:khaata_digital/features/people/domain/person.dart';
import 'package:khaata_digital/features/settings/domain/setting_key.dart';
import 'package:khaata_digital/features/settings/domain/settings_repository.dart';

import '../../helpers/test_app.dart';
import '../../helpers/test_db.dart';
import '../../helpers/ui.dart';

/// Backup & data → Erase all data starts over, e.g. before importing again
/// (DECISIONS #188; feedback: "How to reset to properly import data").
void main() {
  late AppDatabase db;

  setUp(() async {
    db = await setUpTestApp();
    final ledger = TestLedger(db);
    final hbl = await ledger.account('HBL');
    await ledger.expense(hbl, 50000);
    await getIt<PeopleRepository>().create(
      'Ali',
      opening: Money.major(500, Currency.pkr),
    );
    await getIt<SettingsRepository>().write(SettingKey.currencyCode, 'NPR');
    await getIt<SettingsRepository>().write(SettingKey.lastAccountId, hbl);
  });

  testWidgets('asks, then leaves a fresh start; settings stay', (t) async {
    t.view.physicalSize = const Size(1170, 2532);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(const KharchaApp());
    await t.pumpAndSettle();
    await t.tap(
      find.descendant(
        of: find.byType(GlassNavBar),
        matching: find.text('More'),
      ),
    );
    await t.pumpAndSettle();
    await revealAndTap(t, find.byKey(const Key('backupTile')));

    final tile = find.byKey(const Key('eraseAllTile'));
    await revealAndTap(t, tile);
    expect(find.text('Erase all data?'), findsOneWidget);
    await t.tap(find.text('Cancel'));
    await t.pumpAndSettle();
    expect(
      await t.runAsync(() => db.transactionsDao.select(db.transactions).get()),
      hasLength(1),
      reason: 'Cancel keeps everything',
    );

    await t.tap(tile);
    await t.pumpAndSettle();
    await t.tap(find.text('Erase everything'));
    await waitFor(t, find.text('Everything was erased'));

    await t.runAsync(() async {
      expect(await db.select(db.transactions).get(), isEmpty);
      expect(await db.select(db.people).get(), isEmpty);
      final accounts = await db.accountsDao.balances();
      expect(accounts.single.account.name, 'Cash');
      expect(accounts.single.account.currencyCode, 'NPR');
      expect(
        await db.select(db.categories).get(),
        hasLength(CategorySeeds.all.length),
      );
      final settings = getIt<SettingsRepository>();
      expect(await settings.read(SettingKey.currencyCode), 'NPR');
      expect(await settings.read(SettingKey.lastAccountId), '');
    });
  });
}
