import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:khaata_digital/app.dart';
import 'package:khaata_digital/core/di/injection.dart';
import 'package:khaata_digital/core/widgets/pill_button.dart';
import 'package:khaata_digital/features/people/domain/person.dart';
import 'package:khaata_digital/features/transactions/domain/transactions_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khaata_digital/core/error/app_failure.dart';
import 'package:khaata_digital/core/money/currency.dart';
import 'package:khaata_digital/core/money/money.dart';
import 'package:khaata_digital/features/transactions/domain/entry_query.dart';
import 'package:khaata_digital/features/transactions/domain/ledger_entry.dart';
import 'package:khaata_digital/features/transactions/domain/transaction_type.dart';
import 'package:khaata_digital/features/transactions/presentation/form/transaction_form_bloc.dart';

import '../../helpers/test_app.dart';
import '../../helpers/test_repos.dart';
import '../../helpers/ui.dart';

Money rs(int r) => Money.major(r, Currency.pkr);

/// "Ali paid Bilal for me": a transfer between people, saved as two loans
/// through one account that cancel out there (DECISIONS #167).
void main() {
  late TestRepos r;
  late String cash, ali, bilal;

  setUp(() async {
    r = TestRepos();
    cash = await r.cashId();
    ali = await r.people.create('Ali');
    bilal = await r.people.create('Bilal');
    // Ali owes me 5,000; I owe Bilal 1,200.
    await r.ledger.expense(cash, 500000, personId: ali);
    await r.ledger.income(cash, 120000, personId: bilal);
  });
  tearDown(() => r.close());

  Future<Map<String, Money>> balances() async => {
    for (final p in (await r.people.watchOverview().first).people)
      p.person.name: p.balance[Currency.pkr] ?? rs(0),
  };

  Future<int> cashBalance() async =>
      (await r.db.accountsDao.balances()).single.balanceMinor;

  Future<List<EntryView>> listed() async =>
      (await r.transactions.watch(const EntryQuery()).first).items;

  /// A new transfer between people, through Cash.
  Future<TransactionFormBloc> fill(
    String from,
    String to,
    String amount,
  ) async {
    final bloc = r.formBloc()
      ..add(const FormStarted(type: TransactionType.transfer));
    await bloc.stream.firstWhere((s) => s.status == FormStatus.ready);
    bloc
      ..add(TransferEndChanged((id: from, isPerson: true)))
      ..add(TransferEndChanged((id: to, isPerson: true), to: true))
      ..add(AccountChanged(cash))
      ..add(AmountTyped(amount));
    await pumpEventQueue();
    return bloc;
  }

  Future<void> save(TransactionFormBloc bloc) async {
    bloc.add(const FormSubmitted());
    await bloc.stream.firstWhere(
      (s) => s.status == FormStatus.saved || s.problem != null,
    );
  }

  test('both balances move, the account does not', () async {
    final before = await cashBalance();
    final bloc = await fill(ali, bilal, '2000');
    expect(bloc.state.balanceOf(ali, Currency.pkr), rs(5000));
    expect(bloc.state.balanceOf(bilal, Currency.pkr), rs(-1200));
    await save(bloc);
    await bloc.close();

    expect(await balances(), {'Ali': rs(3000), 'Bilal': rs(800)});
    expect(await cashBalance(), before);
  });

  test('the list says who paid whom, on both sides', () async {
    await save(await fill(ali, bilal, '2000'));
    final pair = [
      for (final v in await listed())
        if (v.isPeopleTransfer) v,
    ];
    expect(pair, hasLength(2));
    final aliSide = pair.singleWhere((v) => v.personName == 'Ali');
    expect(aliSide.entry.type, TransactionType.income);
    expect(aliSide.pairedWith, 'Bilal');
    expect(aliSide.peoplePair, (from: 'Ali', to: 'Bilal'));
    final bilalSide = pair.singleWhere((v) => v.personName == 'Bilal');
    expect(bilalSide.peoplePair, (from: 'Ali', to: 'Bilal'));
    expect(aliSide.isSplitPart, isFalse, reason: 'not "1 of 2"');
  });

  test('editing either side opens it whole; a new amount moves both', () async {
    await save(await fill(ali, bilal, '2000'));
    final bilalSide = (await listed()).singleWhere(
      (v) => v.personName == 'Bilal' && v.isPeopleTransfer,
    );
    final bloc = r.formBloc()..add(FormStarted(editId: bilalSide.entry.id));
    final s = await bloc.stream.firstWhere((s) => s.status == FormStatus.ready);
    expect(s.isPeopleTransfer, isTrue);
    expect(s.personId, ali);
    expect(s.toPersonId, bilal);
    expect(s.money, rs(2000), reason: 'one side, not the two added up');

    bloc.add(const AmountTyped('1200'));
    await pumpEventQueue();
    await save(bloc);
    await bloc.close();
    expect(await balances(), {'Ali': rs(3800), 'Bilal': rs(0)});
    expect(
      [
        for (final v in await listed())
          if (v.isPeopleTransfer) v,
      ],
      hasLength(2),
      reason: 'edited in place, nothing added',
    );
  });

  test('deleting one side deletes both; undo brings both back', () async {
    await save(await fill(ali, bilal, '2000'));
    final side = (await listed()).firstWhere((v) => v.isPeopleTransfer);
    await r.transactions.delete(side.entry.id);
    expect(await balances(), {'Ali': rs(5000), 'Bilal': rs(-1200)});
    await r.transactions.restore(side.entry.id);
    expect(await balances(), {'Ali': rs(3000), 'Bilal': rs(800)});
  });

  test('needs two different people', () async {
    final bloc = await fill(ali, ali, '500');
    await save(bloc);
    expect(bloc.state.problem, EntryProblem.samePerson);
    await bloc.close();
  });

  blocTest<TransactionFormBloc, TransactionFormState>(
    'swap turns who paid into who was paid',
    build: () => r.formBloc(),
    act: (b) async {
      b.add(const FormStarted(type: TransactionType.transfer));
      await b.stream.firstWhere((s) => s.status == FormStatus.ready);
      b
        ..add(TransferEndChanged((id: ali, isPerson: true)))
        ..add(TransferEndChanged((id: bilal, isPerson: true), to: true))
        ..add(const TransferSwapped());
    },
    skip: 4,
    verify: (b) {
      expect(b.state.personId, bilal);
      expect(b.state.toPersonId, ali);
    },
  );

  group('in the editor', () {
    setUpAll(() => WidgetController.hitTestWarningShouldBeFatal = true);
    tearDownAll(() => WidgetController.hitTestWarningShouldBeFatal = false);

    testWidgets('Transfer from one person to another: see the effect, save', (
      t,
    ) async {
      final db = await t.runAsync(setUpTestApp);
      final people = getIt<PeopleRepository>();
      await t.runAsync(() async {
        await people.create('Ali');
        await people.create('Bilal');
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
      await t.enterText(find.byKey(const Key('amountField')), '700');
      await t.pumpAndSettle();

      for (final (end, name) in [
        ('transferFrom', 'Ali'),
        ('transferTo', 'Bilal'),
      ]) {
        await revealAndTap(t, find.byKey(Key(end)));
        await t.pumpAndSettle();
        await t.tap(find.text(name).last);
        await t.pumpAndSettle();
      }
      expect(find.byKey(const Key('repeatChip')), findsNothing);
      await revealAndTap(t, find.byKey(const Key('account-Cash')));
      await t.pumpAndSettle();
      await reveal(t, find.byKey(const Key('transferEffect')));
      // Amounts keep "Rs" and the figure together with a no-break space.
      final effect = [
        for (final w in t.widgetList<Text>(
          find.descendant(
            of: find.byKey(const Key('transferEffect')),
            matching: find.byType(Text),
          ),
        ))
          w.data!.replaceAll('\u00a0', ' '),
      ];
      expect(effect, [
        'Ali paid Bilal Rs 700 for you',
        'Ali: Settled → you owe Rs 700',
        'Bilal: Settled → owes you Rs 700',
        "Recorded through Cash; its balance doesn't change.",
      ]);

      FocusManager.instance.primaryFocus?.unfocus();
      await t.pumpAndSettle();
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
      expect(items.where((v) => v.isPeopleTransfer), hasLength(2));
      expect(db, isNotNull);
    });

    testWidgets('From and To straight from their rows, people included '
        '(#210)', (t) async {
      await t.runAsync(setUpTestApp);
      await t.runAsync(() => getIt<PeopleRepository>().create('Ali'));
      t.view.physicalSize = const Size(1170, 2532);
      t.view.devicePixelRatio = 3;
      addTearDown(t.view.reset);
      await t.pumpWidget(const KharchaApp());
      await t.pumpAndSettle();
      await t.tap(find.bySemanticsLabel('Add'));
      await t.pumpAndSettle();
      await t.tap(find.text('Transfer'));
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const Key('amountField')), '500');
      FocusManager.instance.primaryFocus?.unfocus();
      await t.pumpAndSettle();

      PillButton pill(String key) => t.widget(find.byKey(Key(key)));
      await revealAndTap(t, find.byKey(const Key('from-account-Cash')));
      await t.pumpAndSettle();
      await revealAndTap(t, find.byKey(const Key('to-person-Ali')));
      await t.pumpAndSettle();
      expect(find.byType(BottomSheet), findsNothing, reason: 'no sheet');
      expect(pill('from-account-Cash').selected, isTrue);
      expect(pill('to-person-Ali').selected, isTrue);
      // Each end's pick can't also be the other end.
      expect(pill('to-account-Cash').onTap, isNull);
      expect(pill('from-person-Ali').onTap, isNull);
      // The list button still opens everything, with Add person.
      await revealAndTap(t, find.byKey(const Key('transferTo')));
      await t.pumpAndSettle();
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(find.text('Add person'), findsOneWidget);
      await t.tapAt(const Offset(20, 20));
      await t.pumpAndSettle();

      await t.tap(find.byKey(const Key('saveEntry')));
      for (var i = 0; i < 20; i++) {
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await t.pump(const Duration(milliseconds: 100));
      }
      await t.pumpAndSettle();
      final saved = (await t.runAsync(
        () => getIt<TransactionsRepository>().watch(const EntryQuery()).first,
      ))!.items.single;
      expect(saved.personName, 'Ali');
      expect(saved.entry.type, TransactionType.expense);
    });
  });
}
