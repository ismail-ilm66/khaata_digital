import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khaata_digital/app.dart';
import 'package:khaata_digital/core/db/app_database.dart';
import 'package:khaata_digital/core/di/injection.dart';
import 'package:khaata_digital/core/error/app_failure.dart';
import 'package:khaata_digital/core/money/currency.dart';
import 'package:khaata_digital/core/money/money.dart';
import 'package:khaata_digital/features/people/domain/person.dart';
import 'package:khaata_digital/features/transactions/domain/entry_query.dart';
import 'package:khaata_digital/features/transactions/domain/ledger_entry.dart';
import 'package:khaata_digital/features/transactions/domain/transaction_type.dart';
import 'package:khaata_digital/features/transactions/domain/transactions_repository.dart';
import 'package:khaata_digital/features/transactions/presentation/form/transaction_form_bloc.dart';

import '../../helpers/test_app.dart';
import '../../helpers/test_db.dart';
import '../../helpers/test_repos.dart';
import '../../helpers/ui.dart';

Money rs(int r) => Money.major(r, Currency.pkr);

/// Transfer's From and To can each be an account or a person (DECISIONS
/// #180): an account and a person save the loan Loan mode would.
void main() {
  late TestRepos r;
  late String cash, ahmed;

  setUp(() async {
    r = TestRepos();
    cash = await r.cashId();
    ahmed = await r.people.create('Ahmed Bhai');
    // Cash has Rs 10,000; Ahmed owes me Rs 3,000.
    await r.ledger.income(cash, 1300000);
    await r.ledger.expense(cash, 300000, personId: ahmed);
  });
  tearDown(() => r.close());

  TransferEnd account(String id) => (id: id, isPerson: false);
  TransferEnd person(String id) => (id: id, isPerson: true);

  Future<Money> owed() async =>
      (await r.people.watchOverview().first).people.single.balance[Currency
          .pkr] ??
      rs(0);

  Future<TransactionFormBloc> fill(
    TransferEnd from,
    TransferEnd to,
    String amount,
  ) async {
    final bloc = r.formBloc()
      ..add(const FormStarted(type: TransactionType.transfer));
    await bloc.stream.firstWhere((s) => s.status == FormStatus.ready);
    bloc
      ..add(TransferEndChanged(from))
      ..add(TransferEndChanged(to, to: true))
      ..add(AmountTyped(amount));
    await pumpEventQueue();
    return bloc;
  }

  Future<TransactionFormState> save(TransactionFormBloc bloc) async {
    bloc.add(const FormSubmitted());
    final s = await bloc.stream.firstWhere(
      (s) => s.status == FormStatus.saved || s.problem != null,
    );
    await bloc.close();
    return s;
  }

  /// The entry saved for [amount] rupees.
  Future<LedgerEntry> saved(int amount) async =>
      (await r.transactions.watch(const EntryQuery()).first).items
          .singleWhere((v) => v.entry.amount == rs(amount))
          .entry;

  test('account → person is a loan given from that account', () async {
    final bloc = await fill(account(cash), person(ahmed), '2000');
    expect(bloc.state.transferLoan, UdhaarDirection.gave);
    expect((await save(bloc)).status, FormStatus.saved);

    final e = await saved(2000);
    expect(e.type, TransactionType.expense);
    expect(e.personId, ahmed);
    expect(e.accountId, cash);
    expect(e.toAccountId, isNull);
    expect(e.categoryId, isNull);
    expect(await owed(), rs(5000));
    expect(await r.ledger.balanceOf(cash), 800000);
  });

  test('person → account is a loan received into that account', () async {
    final bloc = await fill(person(ahmed), account(cash), '2000');
    expect(bloc.state.transferLoan, UdhaarDirection.received);
    expect((await save(bloc)).status, FormStatus.saved);

    final e = await saved(2000);
    expect(e.type, TransactionType.income);
    expect(e.personId, ahmed);
    expect(e.accountId, cash);
    expect(e.toAccountId, isNull);
    expect(await owed(), rs(1000));
    expect(await r.ledger.balanceOf(cash), 1200000);
  });

  test('swap turns a loan given into one received', () async {
    final bloc = await fill(account(cash), person(ahmed), '500');
    bloc.add(const TransferSwapped());
    await pumpEventQueue();
    expect(bloc.state.fromEnd, person(ahmed));
    expect(bloc.state.toEnd, account(cash));
    expect(bloc.state.amount.text, '500');
    await save(bloc);
    expect((await saved(500)).type, TransactionType.income);
  });

  test('two accounts stay a plain transfer', () async {
    final bank = await r.ledger.account('Bank');
    final bloc = await fill(account(cash), account(bank), '100');
    expect(bloc.state.transferLoan, isNull);
    await save(bloc);
    final e = await saved(100);
    expect(e.type, TransactionType.transfer);
    expect((e.accountId, e.toAccountId, e.personId), (cash, bank, null));
  });

  test('the same thing on both sides is the usual problem', () async {
    var bloc = await fill(person(ahmed), account(cash), '100');
    bloc.add(TransferEndChanged(person(ahmed), to: true));
    await pumpEventQueue();
    expect(bloc.state.toEnd, person(ahmed));
    expect((await save(bloc)).problem, EntryProblem.samePerson);

    bloc = await fill(account(cash), account(cash), '100');
    expect((await save(bloc)).problem, EntryProblem.sameAccount);
  });

  test('a person with nothing on the other side asks where it went', () async {
    final empty = r.formBloc()
      ..add(const FormStarted(type: TransactionType.transfer));
    await empty.stream.firstWhere((s) => s.status == FormStatus.ready);
    empty
      ..add(TransferEndChanged(person(ahmed)))
      ..add(const AmountTyped('100'));
    await pumpEventQueue();
    expect(empty.state.toEnd, isNull, reason: 'Cash was never chosen');
    expect((await save(empty)).problem, EntryProblem.destinationRequired);
  });

  test('a loan still opens in Loan mode, a transfer as a transfer', () async {
    final bank = await r.ledger.account('Bank');
    final loan = await r.ledger.expense(cash, 100, personId: ahmed);
    final transfer = await r.ledger.transfer(cash, bank, 100);

    var bloc = r.formBloc()..add(FormStarted(editId: loan));
    var s = await bloc.stream.firstWhere((s) => s.status == FormStatus.ready);
    expect(s.isUdhaar, isTrue);
    expect(s.isTransfer, isFalse);
    await bloc.close();

    bloc = r.formBloc()..add(FormStarted(editId: transfer));
    s = await bloc.stream.firstWhere((s) => s.status == FormStatus.ready);
    expect((s.fromEnd, s.toEnd), (account(cash), account(bank)));
    await bloc.close();
  });

  group('in the editor', () {
    setUpAll(() => WidgetController.hitTestWarningShouldBeFatal = true);
    tearDownAll(() => WidgetController.hitTestWarningShouldBeFatal = false);

    testWidgets('To lists accounts then people; a person makes it a loan', (
      t,
    ) async {
      final db = (await t.runAsync<AppDatabase>(setUpTestApp))!;
      await t.runAsync(() async {
        final cashId = (await db.accountsDao.balances()).single.account.id;
        final l = TestLedger(db);
        await l.income(cashId, 7430000);
        final sara = await getIt<PeopleRepository>().create('Sara');
        await l.income(cashId, 120000, personId: sara);
        await getIt<PeopleRepository>().create('Ahmed Bhai');
      });
      t.view.physicalSize = const Size(1170, 2532);
      t.view.devicePixelRatio = 3;
      addTearDown(t.view.reset);
      await t.pumpWidget(const KharchaApp());
      await t.pumpAndSettle();

      await t.tap(find.bySemanticsLabel('Add'));
      await t.pumpAndSettle();
      await t.tap(find.text('Transfer'));
      await t.pumpAndSettle();
      expect(find.text('Between people'), findsNothing, reason: 'no switch');
      await t.enterText(find.byKey(const Key('amountField')), '2000');
      await t.pumpAndSettle();
      FocusManager.instance.primaryFocus?.unfocus();
      await t.pumpAndSettle();

      String plain(String s) => s.replaceAll(' ', ' ');
      await revealAndTap(t, find.byKey(const Key('transferFrom')));
      final sheet = find.byType(BottomSheet);
      final texts = [
        for (final w in t.widgetList<Text>(
          find.descendant(of: sheet, matching: find.byType(Text)),
        ))
          plain(w.data!),
      ];
      // In order (the badges' initials aside).
      const expected = [
        'From',
        'Accounts',
        'Cash',
        'Rs 75,500',
        'People',
        'Ahmed Bhai',
        'Settled',
        'Sara',
        'You owe Rs 1,200',
        'Add person',
      ];
      expect(texts.where(expected.contains), expected);
      await t.tap(find.descendant(of: sheet, matching: find.text('Sara')));
      await t.pumpAndSettle();

      await revealAndTap(t, find.byKey(const Key('transferTo')));
      expect(
        find.descendant(of: sheet, matching: find.text('Sara')),
        findsNothing,
        reason: 'already on the other side',
      );
      await t.tap(find.descendant(of: sheet, matching: find.text('Cash')));
      await t.pumpAndSettle();

      expect(find.byKey(const Key('throughAccount')), findsNothing);
      await reveal(t, find.byKey(const Key('transferEffect')));
      final effect = [
        for (final w in t.widgetList<Text>(
          find.descendant(
            of: find.byKey(const Key('transferEffect')),
            matching: find.byType(Text),
          ),
        ))
          plain(w.data!),
      ];
      expect(effect, [
        'Saved as a loan: Sara paid you Rs 2,000 into Cash',
        'Sara: you owe Rs 1,200 → you owe Rs 3,200',
        'Cash: Rs 75,500 → Rs 77,500',
      ]);

      await t.tap(find.byKey(const Key('saveEntry')));
      for (var i = 0; i < 20; i++) {
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await t.pump(const Duration(milliseconds: 100));
      }
      await t.pumpAndSettle();

      final items = (await t.runAsync(
        () => getIt<TransactionsRepository>().watch(const EntryQuery()).first,
      ))!.items;
      final loan = items.firstWhere((v) => v.entry.amount == rs(2000)).entry;
      expect(loan.type, TransactionType.income);
      expect(loan.toAccountId, isNull);
      expect(loan.personId, isNotNull);
    });
  });
}
