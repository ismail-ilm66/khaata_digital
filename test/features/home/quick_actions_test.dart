import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khaata_digital/app.dart';
import 'package:khaata_digital/core/db/app_database.dart';
import 'package:khaata_digital/features/accounts/domain/account_type.dart';
import 'package:khaata_digital/features/transactions/domain/transaction_type.dart';
import 'package:khaata_digital/features/transactions/presentation/form/transaction_form_bloc.dart';

import '../../helpers/test_app.dart';
import '../../helpers/test_db.dart';
import '../../helpers/ui.dart';

/// Home's quick actions open the editor already on the right kind of
/// entry (DECISIONS #149).
void main() {
  late AppDatabase db;

  setUp(() async {
    db = await setUpTestApp();
  });

  Future<void> start(WidgetTester t) async {
    t.view.physicalSize = const Size(1170, 2532);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(const KharchaApp());
    await t.pumpAndSettle();
  }

  /// Taps [action] and returns the editor's state once it's ready.
  Future<TransactionFormState> open(WidgetTester t, String action) async {
    await start(t);
    await revealAndTap(t, find.byKey(Key('quickAction-$action')));
    await waitFor(t, find.byKey(const Key('typePicker')));
    return t
        .element(find.byKey(const Key('typePicker')))
        .read<TransactionFormBloc>()
        .state;
  }

  testWidgets('Expense opens on an expense', (t) async {
    final expense = await open(t, 'expense');
    expect(expense.type, TransactionType.expense);
    expect(expense.isUdhaar, isFalse);
  });

  testWidgets('Income opens on income', (t) async {
    expect((await open(t, 'income')).type, TransactionType.income);
  });

  testWidgets('Transfer opens on a transfer with no account chosen', (t) async {
    final s = await open(t, 'transfer');
    expect(s.type, TransactionType.transfer);
    expect(s.toAccountId, isNull);
  });

  testWidgets('Loan opens "I gave" with no person yet', (t) async {
    final s = await open(t, 'loan');
    expect(s.isUdhaar, isTrue);
    expect(s.type, TransactionType.expense);
    expect(s.personId, isNull);
    expect(find.byKey(const Key('udhaarDirection')), findsOneWidget);
  });

  testWidgets('Invest is a transfer into the savings account', (t) async {
    late String savings;
    await t.runAsync(() async {
      final ledger = TestLedger(db);
      await ledger.account('Meezan Bank');
      savings = await ledger.account('Savings', type: AccountType.savings);
    });
    final s = await open(t, 'invest');
    expect(s.type, TransactionType.transfer);
    expect(s.toAccountId, savings);
  });

  testWidgets('Invest without a savings account is a plain transfer', (
    t,
  ) async {
    final s = await open(t, 'invest');
    expect(s.type, TransactionType.transfer);
    expect(s.toAccountId, isNull);
  });
}
