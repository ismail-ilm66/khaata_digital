import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:go_router/go_router.dart';
import 'package:khaata_digital/app.dart';
import 'package:khaata_digital/core/dates/date_range.dart';
import 'package:khaata_digital/core/db/app_database.dart';
import 'package:khaata_digital/core/di/injection.dart';
import 'package:khaata_digital/core/files/file_gateway.dart';
import 'package:khaata_digital/core/l10n/gen/app_localizations.dart';
import 'package:khaata_digital/core/money/currency.dart';
import 'package:khaata_digital/core/money/money.dart';
import 'package:khaata_digital/core/router/routes.dart';
import 'package:khaata_digital/features/accounts/domain/account.dart';
import 'package:khaata_digital/features/accounts/presentation/account_report.dart';
import 'package:khaata_digital/features/people/domain/person.dart';
import 'package:khaata_digital/features/transactions/domain/entry_query.dart';
import 'package:khaata_digital/features/transactions/domain/transactions_repository.dart';

import '../../helpers/fake_files.dart';
import '../../helpers/test_app.dart';
import '../../helpers/test_db.dart';

Money rs(int r) => Money.major(r, Currency.pkr);

/// An account's statement as a PDF (DECISIONS #181; a user's email).
void main() {
  setUpAll(initializeDateFormatting);
  late AppDatabase db;
  late String cash;
  late String meezan;

  DateTime at(int month, int day) => DateTime(2026, month, day, 12).toUtc();
  final december = DateRange(DateTime(2026, 12), DateTime(2027));

  setUpAll(() => WidgetController.hitTestWarningShouldBeFatal = true);
  tearDownAll(() => WidgetController.hitTestWarningShouldBeFatal = false);

  setUp(() async {
    db = await setUpTestApp();
    final ledger = TestLedger(db);
    cash = (await db.accountsDao.balances()).single.account.id;
    meezan = await ledger.account('Meezan Bank', opening: 1000000);
    final ali = await getIt<PeopleRepository>().create('Ali');
    // November: brought into December's opening balance.
    await ledger.income(cash, 5000000, at: at(11, 25));
    // December.
    await ledger.expense(cash, 645000, at: at(12, 7));
    await ledger.expense(cash, 500000, personId: ali, at: at(12, 10));
    await ledger.transfer(cash, meezan, 1000000, at: at(12, 12));
    await ledger.income(cash, 200000, personId: ali, at: at(12, 20));
  });

  Future<AccountStatement> statementOf(String id) async =>
      (await getIt<AccountsRepository>().watchStatement(id).first)!;

  test('a period opens with the balance before it', () async {
    final s = await statementOf(cash);
    final o = s.over(december);
    expect(o.opening, rs(50000));
    expect(o.lines.map((x) => x.delta), [
      rs(-6450),
      rs(-5000),
      rs(-10000),
      rs(2000),
    ]);
    expect(o.lines.last.after, s.balance);
    final all = s.over(null);
    expect(all.opening, rs(0));
    expect(all.lines, hasLength(5));
  });

  test('the document: totals, titles and every balance', () async {
    final s = await statementOf(cash);
    final page = await getIt<TransactionsRepository>()
        .watch(EntryQuery(accountIds: {cash}, limit: 1000))
        .first;
    final doc = accountDocument(
      s,
      {for (final v in page.items) v.entry.id: v},
      range: december,
      l: lookupAppLocalizations(const Locale('en')),
      subtitle: 'Cash · PKR',
      noCategory: 'No category',
      today: DateTime(2026, 12, 22),
    );
    expect(doc.period, '1 Dec 2026 – 22 Dec 2026');
    final part = doc.parts.single;
    expect(part.tiles.map((t) => t.amount), [
      rs(50000),
      rs(2000),
      rs(21450),
      rs(30550),
    ]);
    expect(part.opening!.balance, rs(50000));
    expect(part.lines.map((x) => x.title), [
      'No category',
      'Ali',
      'Cash → Meezan Bank',
      'Ali',
    ]);
    expect(part.lines[1].detail, 'I gave');
    expect(part.lines[2].second, rs(10000));
    expect(part.lines.last.first, rs(2000));
    expect(part.lines.last.balance, rs(30550));
    // The other side of the transfer is money in for Meezan.
    final m = (await statementOf(meezan)).over(december);
    expect(m.opening, rs(10000));
    expect(m.lines.single.delta, rs(10000));
  });

  testWidgets('share an account statement from its page', (t) async {
    t.view.physicalSize = const Size(1170, 2532);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(const KharchaApp());
    await t.pumpAndSettle();
    unawaited(
      t.element(find.byType(Navigator).last).push(Routes.account(cash)),
    );
    await t.pumpAndSettle();

    await t.tap(find.byKey(const Key('shareAccount')));
    await t.pumpAndSettle();
    // Your own account: no name to put on it.
    expect(find.byKey(const Key('statementName')), findsNothing);
    expect(find.text('5 entries'), findsOneWidget);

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
    expect(pdf.name, startsWith('Kharcha – Cash – '));
    expect(ascii.decode(pdf.bytes.take(5).toList()), '%PDF-');
  });
}
