import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khaata_digital/app.dart';
import 'package:khaata_digital/core/money/currency.dart';
import 'package:khaata_digital/core/money/money.dart';
import 'package:khaata_digital/core/widgets/amount_text.dart';

import '../../helpers/test_app.dart';
import '../../helpers/test_db.dart';

Money rs(int r) => Money.major(r, Currency.pkr);

/// Swiping Home's card shows how earlier months closed (DECISIONS #186;
/// owner email: Hysab Kytab users swipe for last month's closing balance).
void main() {
  testWidgets('swipe back for last month, then back to this month', (t) async {
    final db = await setUpTestApp();
    final ledger = TestLedger(db);
    final cash = (await db.accountsDao.balances()).single.account.id;
    final now = DateTime.now();
    await ledger.income(
      cash,
      rs(10000).minor,
      at: DateTime(now.year, now.month - 1, 10, 12).toUtc(),
    );
    await ledger.expense(
      cash,
      rs(300).minor,
      at: DateTime(now.year, now.month, 1, 12).toUtc(),
    );

    t.view.physicalSize = const Size(1170, 2532);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(const KharchaApp());
    await t.pumpAndSettle();

    Money netWorth() =>
        t.widget<AmountText>(find.byKey(const Key('netWorth'))).money;
    expect(find.text('Net worth'), findsOneWidget);
    expect(netWorth(), rs(9700));
    expect(find.byKey(const Key('backToThisMonth')), findsNothing);

    // Towards the start edge goes back in time: a fling to the right.
    await t.fling(
      find.byKey(const Key('monthSwipe')),
      const Offset(300, 0),
      1500,
    );
    await t.pumpAndSettle();
    expect(find.text('Closing balance'), findsOneWidget);
    expect(netWorth(), rs(10000));
    expect(find.byKey(const Key('openedAt')), findsOneWidget);

    // Nothing older than the first entry.
    await t.fling(
      find.byKey(const Key('monthSwipe')),
      const Offset(300, 0),
      1500,
    );
    await t.pumpAndSettle();
    expect(netWorth(), rs(10000));

    await t.tap(find.byKey(const Key('backToThisMonth')));
    await t.pumpAndSettle();
    expect(find.text('Net worth'), findsOneWidget);
    expect(netWorth(), rs(9700));
    expect(find.byKey(const Key('openedAt')), findsNothing);
  });

  testWidgets('no history, no swiping', (t) async {
    await setUpTestApp();
    await t.pumpWidget(const KharchaApp());
    await t.pumpAndSettle();
    expect(find.byKey(const Key('monthSwipe')), findsNothing);
  });
}
