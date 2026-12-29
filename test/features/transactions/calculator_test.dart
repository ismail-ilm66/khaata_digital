import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khaata_digital/app.dart';
import 'package:khaata_digital/core/di/injection.dart';
import 'package:khaata_digital/features/transactions/domain/entry_query.dart';
import 'package:khaata_digital/features/transactions/domain/transactions_repository.dart';

import '../../helpers/test_app.dart';

/// The calculator beside the amount (Play review, 29 Dec; #219).
void main() {
  setUpAll(() => WidgetController.hitTestWarningShouldBeFatal = true);
  tearDownAll(() => WidgetController.hitTestWarningShouldBeFatal = false);
  setUp(setUpTestApp);

  Future<void> openAdd(WidgetTester t) async {
    t.view.physicalSize = const Size(1080, 1920); // a small 360 × 640 phone
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(const KharchaApp());
    await t.pumpAndSettle();
    await t.tap(find.bySemanticsLabel('Add'));
    await t.pumpAndSettle();
  }

  Future<void> keys(WidgetTester t, List<String> names) async {
    for (final k in names) {
      await t.tap(find.byKey(ValueKey('calc-$k')));
      await t.pump();
    }
  }

  String text(WidgetTester t, String key) =>
      t.widget<Text>(find.byKey(Key(key))).data!.replaceAll('\u00A0', ' ');

  testWidgets('1200 + 350 becomes the amount, and saves as Rs 1,550', (
    t,
  ) async {
    await openAdd(t);
    await t.tap(find.byKey(const Key('calculatorButton')));
    await t.pumpAndSettle();
    expect(
      t.widget<FilledButton>(find.byKey(const Key('calcUse'))).onPressed,
      isNull,
      reason: 'nothing to use yet',
    );

    await keys(t, ['d1', 'd2', 'doubleZero', 'plus', 'd3', 'd5', 'd0']);
    expect(text(t, 'calcSum'), '1,200 + 350');
    expect(text(t, 'calcAnswer'), 'Rs 1,550');
    expect(find.text('Use Rs\u00A01,550'), findsOneWidget);

    await t.tap(find.byKey(const Key('calcUse')));
    await t.pumpAndSettle();
    final field = t.widget<EditableText>(
      find.descendant(
        of: find.byKey(const Key('amountField')),
        matching: find.byType(EditableText),
      ),
    );
    expect(field.controller.text, '1,550');

    await t.tap(find.byKey(const Key('account-Cash')));
    await t.tap(find.byKey(const Key('category-Food & Drink')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('saveEntry')));
    await t.pumpAndSettle();
    final saved =
        (await getIt<TransactionsRepository>().watch(const EntryQuery()).first)
            .items
            .single;
    expect(saved.entry.amount.minor, 155000);
  });

  testWidgets('starts from the typed amount; closing it changes nothing', (
    t,
  ) async {
    await openAdd(t);
    await t.enterText(find.byKey(const Key('amountField')), '800');
    await t.tap(find.byKey(const Key('calculatorButton')));
    await t.pumpAndSettle();
    expect(text(t, 'calcAnswer'), 'Rs 800');

    await keys(t, ['times', 'd3']);
    expect(text(t, 'calcAnswer'), 'Rs 2,400');
    // Closed without Use.
    await t.tapAt(const Offset(180, 40));
    await t.pumpAndSettle();
    final field = t.widget<EditableText>(
      find.descendant(
        of: find.byKey(const Key('amountField')),
        matching: find.byType(EditableText),
      ),
    );
    expect(field.controller.text, '800');
  });
}
