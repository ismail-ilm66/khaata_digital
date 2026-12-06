import 'dart:async';

import 'package:drift/drift.dart';
import 'package:drift/isolate.dart';
import 'package:drift/native.dart';
import 'package:drift/remote.dart';
import 'package:stream_channel/stream_channel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khaata_digital/core/db/app_database.dart';
import 'package:khaata_digital/core/error/app_failure.dart';
import 'package:khaata_digital/core/money/currency.dart';
import 'package:khaata_digital/core/money/money.dart';
import 'package:khaata_digital/features/accounts/data/accounts_repository_impl.dart';
import 'package:khaata_digital/features/accounts/domain/account.dart';
import 'package:khaata_digital/features/accounts/domain/account_type.dart';
import 'package:khaata_digital/features/categories/data/categories_repository_impl.dart';
import 'package:khaata_digital/features/categories/domain/category_kind.dart';
import 'package:khaata_digital/features/people/data/people_repository_impl.dart';
import 'package:khaata_digital/features/transactions/data/transactions_repository_impl.dart';
import 'package:khaata_digital/features/import_export/data/import_service.dart';

import '../../helpers/test_receipts.dart';

/// Crashlytics, 1.0.5 (10): adding an account named like one that exists
/// crashed the app. In the app the database runs in a background isolate,
/// so its errors arrive wrapped (DriftRemoteException) and the duplicate
/// name check never matched. Tests opened it in place and never saw that.
/// Here it runs in an isolate, as in the app.
void main() {
  late DriftIsolate isolate;
  late AppDatabase db;

  setUp(() async {
    isolate = await DriftIsolate.spawn(NativeDatabase.memory);
    db = AppDatabase(await isolate.connect(singleClientMode: true));
  });
  tearDown(() => db.close());

  test('a taken account name is a DuplicateNameFailure, not a crash', () async {
    final repo = AccountsRepositoryImpl(db);
    final cash = AccountDraft(
      name: 'Cash',
      type: AccountType.cash,
      currency: Currency.pkr,
      openingBalance: Money.major(27500, Currency.pkr),
      iconKey: 'cash',
    );
    // The seeded Cash account is already there.
    await expectLater(repo.create(cash), throwsA(isA<DuplicateNameFailure>()));
    await repo.create(
      AccountDraft(
        name: 'Wallet',
        type: AccountType.cash,
        currency: Currency.pkr,
        openingBalance: Money.zero(Currency.pkr),
      ),
    );
    expect((await db.accountsDao.balances()).map((b) => b.account.name), {
      'Cash',
      'Wallet',
    });
  });

  test('categories and people too', () async {
    await expectLater(
      CategoriesRepositoryImpl(
        db,
      ).create(name: 'Grocery', kind: CategoryKind.expense),
      throwsA(isA<DuplicateNameFailure>()),
    );
    final people = PeopleRepositoryImpl(
      db,
      TransactionsRepositoryImpl(db, testReceiptStore()),
    );
    await people.create('Ali');
    await expectLater(
      people.create('ali'),
      throwsA(isA<DuplicateNameFailure>()),
    );
  });

  test('a failed import still names the broken rule', () async {
    Object? error;
    try {
      await db.customStatement(
        'INSERT INTO accounts (id, created_at, updated_at, sort_order, name, '
        "type, currency_code) VALUES ('x', 0, 0, 9, 'Cash', 'cash', 'PKR')",
      );
    } catch (e) {
      error = e;
    }
    expect(ImportService.failureReason(error!), startsWith('2067 '));
  });

  test('the in-place database the other tests use behaves the same', () async {
    final local = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    addTearDown(local.close);
    await expectLater(
      AccountsRepositoryImpl(local).create(
        AccountDraft(
          name: 'Cash',
          type: AccountType.cash,
          currency: Currency.pkr,
          openingBalance: Money.zero(Currency.pkr),
        ),
      ),
      throwsA(isA<DuplicateNameFailure>()),
    );
  });

  // Crashlytics, 1.0.6 (12): the same crash for people. When the database
  // was first opened by the background job's engine, the app connects
  // across isolate groups and drift sends errors as text, not objects.
  test('errors sent as text are understood too', () async {
    final server = DriftServer(NativeDatabase.memory());
    final channel = StreamChannelController<Object?>();
    unawaited(server.serve(channel.foreign, serialize: true));
    final text = AppDatabase(
      await connectToRemoteAndInitialize(channel.local, serialize: true),
    );
    addTearDown(() async {
      await text.close();
      await server.shutdown();
    });

    final people = PeopleRepositoryImpl(
      text,
      TransactionsRepositoryImpl(text, testReceiptStore()),
    );
    await people.create('Sara');
    await expectLater(
      people.create('Sara'),
      throwsA(isA<DuplicateNameFailure>()),
    );
    await expectLater(
      AccountsRepositoryImpl(text).create(
        AccountDraft(
          name: 'Cash',
          type: AccountType.cash,
          currency: Currency.pkr,
          openingBalance: Money.zero(Currency.pkr),
        ),
      ),
      throwsA(isA<DuplicateNameFailure>()),
    );

    Object? error;
    try {
      await text.customStatement(
        'INSERT INTO accounts (id, created_at, updated_at, sort_order, name, '
        "type, currency_code) VALUES ('x', 0, 0, 9, 'Cash', 'cash', 'PKR')",
      );
    } catch (e) {
      error = e;
    }
    final reason = ImportService.failureReason(error!);
    expect(reason, startsWith('2067 '));
    expect(reason, contains('accounts.name'));
    expect(
      reason,
      isNot(contains("'Cash'")),
      reason: "the user's data stays out",
    );
  });
}
