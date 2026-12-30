import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:khaata_digital/app.dart';
import 'package:khaata_digital/core/money/currency.dart';
import 'package:khaata_digital/core/money/money.dart';
import 'package:khaata_digital/core/router/routes.dart';
import 'package:khaata_digital/core/widgets/glass_nav_bar.dart';
import 'package:khaata_digital/features/transactions/presentation/form/transaction_form_bloc.dart';

import '../../helpers/test_app.dart';
import '../../helpers/test_db.dart';
import '../../helpers/ui.dart';

/// "Add to (account)" on an account's page (user email: "I am deep in my
/// transaction history… I had to go back to add that new transaction";
/// DECISIONS #227, option B).
void main() {
  late String meezan;

  setUp(() async {
    final db = await setUpTestApp();
    meezan = await TestLedger(db).account('Meezan Bank');
    await TestLedger(db).expense(meezan, Money.major(500, Currency.pkr).minor);
  });

  Future<void> open(WidgetTester t, String id) async {
    t.view.physicalSize = const Size(1170, 2532);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(const KharchaApp());
    await t.pumpAndSettle();
    unawaited(t.element(find.byType(GlassNavBar)).push(Routes.account(id)));
    await waitFor(t, find.byKey(const Key('accountBalance')));
  }

  testWidgets('adds with this account picked, then back to the account', (
    t,
  ) async {
    await open(t, meezan);
    expect(find.text('Add to Meezan Bank'), findsOneWidget);

    await t.tap(find.byKey(const Key('addInAccount')));
    await waitFor(t, find.byKey(const Key('saveEntry')));
    final state = t
        .element(find.byKey(const Key('saveEntry')))
        .read<TransactionFormBloc>()
        .state;
    expect(state.accountId, meezan);

    await t.enterText(find.byKey(const Key('amountField')), '700');
    await t.pump();
    await t.tap(find.byKey(const Key('category-Food & Drink')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('saveEntry')));
    await waitFor(t, find.byKey(const Key('accountBalance')));
    expect(find.byKey(const Key('addInAccount')), findsOneWidget);
    expect(find.textContaining('700'), findsWidgets);
  });

  testWidgets('a long name says "Add here"', (t) async {
    final db = await setUpTestApp();
    final id = await TestLedger(
      db,
    ).account('Standard Chartered Saadiq Savings');
    await open(t, id);
    expect(find.text('Add here'), findsOneWidget);
  });
}
