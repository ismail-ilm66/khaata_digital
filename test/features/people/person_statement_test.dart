import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:khaata_digital/core/dates/date_range.dart';
import 'package:khaata_digital/core/money/currency.dart';
import 'package:khaata_digital/core/money/money.dart';
import 'package:khaata_digital/features/people/data/people_repository_impl.dart';
import 'package:khaata_digital/features/people/domain/person_statement.dart';
import 'package:khaata_digital/core/l10n/gen/app_localizations.dart';
import 'package:khaata_digital/core/pdf/statement_document.dart';
import 'package:khaata_digital/features/people/presentation/statement_pdf.dart';

import '../../helpers/test_repos.dart';

Money rs(int r) => Money.major(r, Currency.pkr);

/// A person's statement for the shared PDF (DECISIONS #178).
void main() {
  setUpAll(initializeDateFormatting);
  late TestRepos r;
  late PeopleRepositoryImpl repo;
  late String cash;
  late String ahmed;

  DateTime at(int month, int day) => DateTime(2026, month, day, 12).toUtc();
  final octToDec = DateRange(DateTime(2026, 10), DateTime(2026, 12, 21));

  setUp(() async {
    r = TestRepos();
    repo = PeopleRepositoryImpl(r.db, r.transactions);
    cash = await r.cashId();
    ahmed = await repo.create('Ahmed Bhai', opening: rs(500));
    // Before the period: given 1,500 → 2,000 with the starting balance.
    await r.ledger.expense(cash, 150000, personId: ahmed, at: at(9, 10));
    // In it.
    await r.ledger.expense(cash, 500000, personId: ahmed, at: at(10, 4));
    await r.ledger.income(cash, 200000, personId: ahmed, at: at(10, 18));
    await r.ledger.expense(cash, 150000, personId: ahmed, at: at(11, 2));
    await r.ledger.income(cash, 300000, personId: ahmed, at: at(11, 21));
    await repo.writeOff(ahmed, rs(300), occurredAt: at(12, 15));
    // After it.
    await r.ledger.expense(cash, 10000, personId: ahmed, at: at(12, 22));
  });
  tearDown(() => r.close());

  Future<PersonStatement> statement({DateRange? range}) async =>
      PersonStatement.of(
        (await repo.watchPerson(ahmed).first)!,
        await repo.watchLedger(ahmed).first,
        range: range,
        primary: Currency.pkr,
      );

  test('a period opens with what was owed before it', () async {
    final s = (await statement(range: octToDec)).sections.single;
    expect(s.broughtForward, rs(2000));
    expect(s.rows, hasLength(5));
    expect(s.rows.first.occurredAt, at(10, 4));
    expect(s.given, rs(6500));
    expect(s.received, rs(5000));
    expect(s.writtenOff, rs(300));
    expect(s.forgiven, rs(0));
    expect(s.closing, rs(3200));
    expect(s.broughtForward + s.given - s.received - s.writtenOff, s.closing);
  });

  test('all time: the starting balance is brought forward', () async {
    final st = await statement();
    final s = st.sections.single;
    expect(s.broughtForward, rs(500));
    expect(s.rows, hasLength(7));
    expect(s.closing, rs(3300));
    expect(st.rowCount, 7);
  });

  test('a quiet period with nothing owed has nothing to show', () async {
    final settled = await repo.create('Sara');
    await r.ledger.expense(cash, 10000, personId: settled, at: at(1, 5));
    await r.ledger.income(cash, 10000, personId: settled, at: at(1, 6));
    final st = PersonStatement.of(
      (await repo.watchPerson(settled).first)!,
      await repo.watchLedger(settled).first,
      range: octToDec,
    );
    expect(st.sections, isEmpty);
    expect(st.rowCount, 0);
  });

  test('pages split every row once, in order', () async {
    for (var i = 0; i < 60; i++) {
      await r.ledger.expense(cash, 100, personId: ahmed, at: at(10, 5));
    }
    final st = await statement(range: octToDec);
    final pages = paginate(
      personDocument(
        st,
        l: lookupAppLocalizations(const Locale('en')),
        me: '',
        today: DateTime(2026, 12, 21),
      ),
    );
    expect(pages.length, greaterThan(2));
    expect(pages.first.first, isTrue);
    expect(pages.skip(1).every((p) => !p.first), isTrue);
    expect(
      [for (final p in pages) ...p.lines],
      [for (var i = 0; i < st.sections.single.rows.length; i++) i],
    );
  });
}
