import 'package:flutter_test/flutter_test.dart';
import 'package:khaata_digital/core/dates/calendar_day.dart';
import 'package:khaata_digital/core/money/currency.dart';
import 'package:khaata_digital/core/money/money.dart';
import 'package:khaata_digital/features/transactions/domain/entry_query.dart';
import 'package:khaata_digital/features/transactions/domain/transaction_type.dart';
import 'package:khaata_digital/features/transactions/presentation/form/transaction_form_bloc.dart';
import 'package:khaata_digital/features/warranties/domain/warranty.dart';

import '../../helpers/test_repos.dart';

/// A warranty chosen in Add more is saved with the expense: from its day,
/// at its price, and can be changed or taken off when editing.
void main() {
  late TestRepos r;
  late TransactionFormBloc bloc;

  setUp(() {
    r = TestRepos();
    bloc = r.formBloc();
  });
  tearDown(() async {
    await bloc.close();
    await r.close();
  });

  Future<TransactionFormState> send(TransactionFormEvent event) async {
    bloc.add(event);
    await Future<void>.delayed(Duration.zero);
    await pumpEventQueue();
    return bloc.state;
  }

  WarrantyDraft oneYear([String item = 'Fridge']) => WarrantyDraft(
    item: item,
    start: CalendarDay.of(DateTime.now()),
    months: 12,
  );

  Future<String> addExpense({WarrantyDraft? warranty}) async {
    await send(const FormStarted());
    await send(AccountChanged(await r.cashId()));
    await send(const AmountTyped('85000'));
    await send(CategoryTapped(await r.categoryId('Home')));
    await send(const NoteChanged('Haier fridge'));
    await send(DateChanged(DateTime(2026, 12, 20, 15)));
    if (warranty != null) await send(WarrantyChanged(warranty));
    final s = await send(const FormSubmitted());
    expect(s.status, FormStatus.saved);
    return (await r.transactions.watch(const EntryQuery()).first)
        .items
        .single
        .entry
        .id;
  }

  test('saved with the expense: its day, its price', () async {
    final tx = await addExpense(warranty: oneYear());
    final w = (await r.warranties.forTransaction(tx))!;
    expect(w.item, 'Fridge');
    expect(w.start, const CalendarDay(2026, 12, 20));
    expect(w.end, const CalendarDay(2027, 12, 20));
    expect(w.price, Money.major(85000, Currency.pkr));
  });

  test('an empty item falls back to the note', () async {
    final tx = await addExpense(warranty: oneYear(''));
    expect((await r.warranties.forTransaction(tx))!.item, 'Haier fridge');
  });

  test('none chosen: none saved', () async {
    await addExpense();
    expect(await r.warranties.watchAll().first, isEmpty);
  });

  test('editing shows it, changes it, and takes it off', () async {
    final tx = await addExpense(warranty: oneYear());

    final edit = r.formBloc();
    addTearDown(edit.close);
    Future<TransactionFormState> sendEdit(TransactionFormEvent e) async {
      edit.add(e);
      await Future<void>.delayed(Duration.zero);
      await pumpEventQueue();
      return edit.state;
    }

    var s = await sendEdit(FormStarted(editId: tx));
    expect(s.warranty?.months, 12);
    expect(s.warrantyOn, tx);
    expect(s.canWarranty, isTrue);

    await sendEdit(
      WarrantyChanged(
        WarrantyDraft(
          item: 'Fridge',
          start: const CalendarDay(2026, 12, 20),
          months: 36,
        ),
      ),
    );
    s = await sendEdit(const FormSubmitted());
    expect(s.status, FormStatus.saved);
    final all = await r.warranties.watchAll().first;
    expect(all.single.months, 36, reason: 'the same one, changed');

    final again = r.formBloc();
    addTearDown(again.close);
    again.add(FormStarted(editId: tx));
    await pumpEventQueue();
    again.add(const WarrantyChanged(null));
    await pumpEventQueue();
    again.add(const FormSubmitted());
    await pumpEventQueue();
    expect(again.state.status, FormStatus.saved);
    expect(await r.warranties.watchAll().first, isEmpty);
  });

  test('turned into income, it loses its warranty', () async {
    final tx = await addExpense(warranty: oneYear());
    final edit = r.formBloc();
    addTearDown(edit.close);
    edit.add(FormStarted(editId: tx));
    await pumpEventQueue();
    edit.add(const TypeChanged(TransactionType.income));
    await pumpEventQueue();
    expect(edit.state.canWarranty, isFalse);
    edit.add(CategoryTapped(await r.categoryId('Salary')));
    await pumpEventQueue();
    edit.add(const FormSubmitted());
    await pumpEventQueue();
    expect(edit.state.status, FormStatus.saved);
    expect(await r.warranties.watchAll().first, isEmpty);
  });
}
