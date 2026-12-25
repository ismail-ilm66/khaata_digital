import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:khaata_digital/app.dart';
import 'package:khaata_digital/core/money/currency.dart';
import 'package:khaata_digital/core/money/money.dart';
import 'package:khaata_digital/core/router/routes.dart';
import 'package:khaata_digital/core/widgets/amount_text.dart';
import 'package:khaata_digital/core/widgets/glass_nav_bar.dart';
import 'package:khaata_digital/core/widgets/pill_button.dart';

import '../../helpers/test_app.dart';
import '../../helpers/test_db.dart';
import '../../helpers/ui.dart';

/// An account's page, a month at a time (user email, ex-Hysab Kitab: "tap
/// an account and go back and forth through its months"; DECISIONS #193).
Money rs(int r) => Money.major(r, Currency.pkr);

void main() {
  late String hbl;
  final now = DateTime.now();
  DateTime day(int monthsBack, int d) =>
      DateTime(now.year, now.month - monthsBack, d, 12).toUtc();

  setUp(() async {
    final db = await setUpTestApp();
    final l = TestLedger(db);
    hbl = await l.account('HBL', opening: rs(50000).minor);
    // Last month: +120,000 −18,000 → closes at 152,000.
    await l.income(hbl, rs(120000).minor, at: day(1, 2));
    await l.expense(hbl, rs(18000).minor, at: day(1, 15));
    // This month: −6,400 → 145,600.
    await l.expense(hbl, rs(6400).minor, at: day(0, 1));
  });

  Future<void> open(WidgetTester t) async {
    t.view.physicalSize = const Size(1170, 2532);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(const KharchaApp());
    await t.pumpAndSettle();
    unawaited(t.element(find.byType(GlassNavBar)).push(Routes.account(hbl)));
    await waitFor(t, find.byKey(const Key('accountBalance')));
  }

  Money shown(WidgetTester t, String key) =>
      t.widget<AmountText>(find.byKey(Key(key))).money;

  testWidgets('step back a month and back again', (t) async {
    await open(t);
    expect(shown(t, 'accountMonthBalance'), rs(145600));
    expect(shown(t, 'accountMonthOut'), rs(6400));
    expect(find.byKey(const Key('accountOpenedAt')), findsNothing);
    expect(find.text('Rs 18,000'), findsNothing, reason: 'only this month');

    await t.tap(
      find.descendant(
        of: find.byKey(const Key('accountMonth')),
        matching: find.byKey(const Key('previousPeriod')),
      ),
    );
    await waitFor(t, find.byKey(const Key('accountOpenedAt')));
    expect(find.text('Closing balance'), findsOneWidget);
    expect(shown(t, 'accountMonthBalance'), rs(152000));
    expect(
      t.widget<Text>(find.byKey(const Key('accountOpenedAt'))).data,
      matches(RegExp(r'^Opened at Rs\s50,000$')),
    );
    expect(shown(t, 'accountMonthIn'), rs(120000));
    expect(shown(t, 'accountMonthOut'), rs(18000));
    expect(find.textContaining('18,000'), findsWidgets);
    expect(
      find.textContaining('6,400'),
      findsNothing,
      reason: 'not this month',
    );

    // Nothing older than the first entry's month: the arrow is dimmed.
    expect(
      find.descendant(
        of: find.byKey(const Key('accountMonth')),
        matching: find.byKey(const Key('previousPeriod')),
      ),
      findsNothing,
    );

    await t.tap(find.byKey(const Key('backToThisMonth')));
    await waitFor(t, find.text('Balance'));
    expect(shown(t, 'accountMonthBalance'), rs(145600));
    expect(find.byKey(const Key('backToThisMonth')), findsNothing);
  });

  testWidgets('a swipe steps months too', (t) async {
    await open(t);
    // Towards the start edge goes back in time: a fling to the right.
    await t.fling(
      find.byKey(const Key('monthSwipe')).last,
      const Offset(300, 0),
      1000,
    );
    await waitFor(t, find.byKey(const Key('accountOpenedAt')));
    expect(shown(t, 'accountMonthBalance'), rs(152000));
    await t.fling(
      find.byKey(const Key('monthSwipe')).last,
      const Offset(-300, 0),
      1000,
    );
    await waitFor(t, find.text('Balance'));
    expect(shown(t, 'accountMonthBalance'), rs(145600));
  });

  testWidgets('sharing from an earlier month starts on that month', (t) async {
    await open(t);
    await t.tap(
      find.descendant(
        of: find.byKey(const Key('accountMonth')),
        matching: find.byKey(const Key('previousPeriod')),
      ),
    );
    await waitFor(t, find.byKey(const Key('accountOpenedAt')));
    await t.tap(find.byKey(const Key('shareAccount')));
    await t.pumpAndSettle();
    PillButton pill(String p) =>
        t.widget<PillButton>(find.byKey(Key('statement-$p')));
    expect(pill('lastMonth').selected, isTrue);
    expect(pill('all').selected, isFalse);
  });
}
