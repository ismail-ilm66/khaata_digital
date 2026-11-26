import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khaata_digital/app.dart';
import 'package:khaata_digital/core/dates/calendar_day.dart';
import 'package:khaata_digital/core/di/injection.dart';
import 'package:khaata_digital/core/money/currency.dart';
import 'package:khaata_digital/core/money/money.dart';
import 'package:khaata_digital/features/to_pay/domain/planned_payment.dart';

import '../../helpers/test_app.dart';
import '../../helpers/ui.dart';

/// Home's To pay row names the most pressing item and sums the rest
/// (DECISIONS #157).
void main() {
  setUp(() async => setUpTestApp());

  Future<void> add(String title, int rupees, CalendarDay? due) =>
      getIt<ToPayRepository>().add(
        PlannedPaymentDraft(
          title: title,
          amount: Money.major(rupees, Currency.pkr),
          dueOn: due,
        ),
      );

  Finder inRow(String text) => find.descendant(
    of: find.byKey(const Key('homeToPay')),
    matching: find.text(text),
  );

  testWidgets('the soonest by name, then how many more and the total', (
    t,
  ) async {
    final today = DateTime.now();
    await t.runAsync(() async {
      await add('Internet bill', 3500, CalendarDay.of(today));
      await add(
        'Rent',
        40000,
        CalendarDay.of(today.add(const Duration(days: 9))),
      );
      await add('Gift', 2000, null);
    });
    t.view.physicalSize = const Size(1170, 2532);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(const KharchaApp());
    await t.pumpAndSettle();
    await reveal(t, find.byKey(const Key('homeToPay')));
    expect(inRow('Internet bill due Today'), findsOneWidget);
    expect(inRow('+2 more · Rs 45,500 to pay'), findsOneWidget);
  });

  testWidgets('an overdue one says so', (t) async {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    await t.runAsync(() => add('Electricity', 4200, CalendarDay.of(yesterday)));
    t.view.physicalSize = const Size(1170, 2532);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(const KharchaApp());
    await t.pumpAndSettle();
    await reveal(t, find.byKey(const Key('homeToPay')));
    expect(inRow('Electricity was due Yesterday'), findsOneWidget);
    expect(inRow('Rs 4,200 to pay'), findsOneWidget);
  });
}
