import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:khaata_digital/app.dart';
import 'package:khaata_digital/core/db/app_database.dart';
import 'package:khaata_digital/core/di/injection.dart';
import 'package:khaata_digital/core/files/file_gateway.dart';
import 'package:khaata_digital/core/money/currency.dart';
import 'package:khaata_digital/core/money/money.dart';
import 'package:khaata_digital/core/money/money_format.dart';
import 'package:khaata_digital/core/router/routes.dart';
import 'package:khaata_digital/features/people/domain/person.dart';
import 'package:khaata_digital/features/settings/domain/setting_key.dart';
import 'package:khaata_digital/features/settings/domain/settings_repository.dart';

import '../../helpers/fake_files.dart';
import '../../helpers/test_app.dart';
import '../../helpers/test_db.dart';

/// Share report on a person's page (DECISIONS #178).
void main() {
  late AppDatabase db;
  late String cash;

  setUpAll(() => WidgetController.hitTestWarningShouldBeFatal = true);
  tearDownAll(() => WidgetController.hitTestWarningShouldBeFatal = false);

  setUp(() async {
    db = await setUpTestApp();
    cash = (await db.accountsDao.balances()).single.account.id;
  });

  Future<void> open(WidgetTester t, String person) async {
    t.view.physicalSize = const Size(1170, 2532);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(const KharchaApp());
    await t.pumpAndSettle();
    unawaited(
      t.element(find.byType(Navigator).last).push(Routes.person(person)),
    );
    await t.pumpAndSettle();
  }

  testWidgets('no entries, no share button', (t) async {
    final sara = (await t.runAsync(
      () => getIt<PeopleRepository>().create('Sara'),
    ))!;
    await open(t, sara);
    expect(find.byKey(const Key('shareStatement')), findsNothing);
  });

  testWidgets('pick a period, add your name, share a PDF', (t) async {
    final ali = (await t.runAsync(() async {
      final id = await getIt<PeopleRepository>().create('Ali');
      await TestLedger(db).expense(
        cash,
        500000,
        personId: id,
        at: DateTime.now().subtract(const Duration(days: 400)).toUtc(),
      );
      await TestLedger(
        db,
      ).income(cash, 200000, personId: id, at: DateTime.now().toUtc());
      return id;
    }))!;
    await open(t, ali);
    final owes =
        'Ali owes you ${const MoneyFormat().format(Money.major(3000, Currency.pkr))}';

    await t.tap(find.byKey(const Key('shareStatement')));
    await t.pumpAndSettle();
    // All time: both entries.
    expect(find.text('2 entries'), findsOneWidget);
    expect(find.text(owes), findsOneWidget);

    // This month: the old loan is brought forward, not listed.
    await t.tap(find.byKey(const Key('statement-month')));
    await t.pumpAndSettle();
    expect(find.text('1 entry'), findsOneWidget);
    expect(find.text(owes), findsOneWidget);

    await t.enterText(find.byKey(const Key('statementName')), ' Hasan ');
    await t.tap(find.byKey(const Key('statementShare')));
    final files = getIt<FileGateway>() as FakeFileGateway;
    for (var i = 0; i < 100 && files.shared.isEmpty; i++) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await t.pump();
    }
    await t.pumpAndSettle();

    final pdf = files.shared.single;
    expect(pdf.name, startsWith('Kharcha – Ali – '));
    expect(pdf.name, endsWith('.pdf'));
    expect(ascii.decode(pdf.bytes.take(5).toList()), '%PDF-');
    expect(find.byKey(const Key('statementShare')), findsNothing);
    // The name is remembered for next time.
    expect(
      await t.runAsync(
        () => getIt<SettingsRepository>().read(SettingKey.reportName),
      ),
      'Hasan',
    );
  });
}
