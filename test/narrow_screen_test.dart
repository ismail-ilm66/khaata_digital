import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:khaata_digital/app.dart';
import 'package:khaata_digital/core/dates/budget_cycle.dart';
import 'package:khaata_digital/core/dates/calendar_day.dart';
import 'package:khaata_digital/features/to_pay/domain/planned_payment.dart';
import 'package:khaata_digital/core/db/app_database.dart';
import 'package:khaata_digital/core/di/injection.dart';
import 'package:khaata_digital/core/money/currency.dart';
import 'package:khaata_digital/core/money/money.dart';
import 'package:khaata_digital/core/router/routes.dart';
import 'package:khaata_digital/core/widgets/glass_nav_bar.dart';
import 'package:khaata_digital/features/backup/data/backup_service.dart';
import 'package:khaata_digital/features/recurring/domain/recurrence.dart';
import 'package:khaata_digital/features/recurring/domain/recurring_rule.dart';
import 'package:khaata_digital/features/settings/presentation/cubit/locale_cubit.dart';
import 'package:khaata_digital/features/transactions/domain/ledger_entry.dart';
import 'package:khaata_digital/features/transactions/domain/transaction_type.dart';
import 'package:khaata_digital/features/warranties/domain/warranty.dart';

import 'helpers/test_app.dart';
import 'helpers/test_db.dart';
import 'helpers/ui.dart';

/// Narrow phones (user email: "some options not visible in portrait, we
/// have to turn the screen"; DECISIONS #192): every screen, scrolled to
/// the end, at 320 dp wide with Android's largest text (×2), in English
/// and Urdu, with real data, lays out without a single overflow.
void main() {
  late AppDatabase db;
  late String entryId;
  late String personId;
  late String warrantyId;
  late List<int> backupBytes;

  Future<void> seed() async {
    db = await setUpTestApp();
    final l = TestLedger(db);
    final cash = (await db.accountsDao.balances()).single.account.id;
    final bank = await l.account('Meezan Bank', opening: 15000000);
    final food = (await db.categoriesDao.active())
        .firstWhere((c) => c.name == 'Food & Drink')
        .id;
    personId = await db.peopleDao.create(name: 'مدثر بھائی');
    final now = DateTime.now().toUtc();
    await l.income(bank, 25000000, at: now);
    entryId = await l.expense(
      bank,
      1234550,
      categoryId: food,
      at: now.subtract(const Duration(days: 1)),
    );
    await l.transfer(bank, cash, 500000);
    await l.expense(cash, 450000, personId: personId, at: now);
    await db.budgetsDao.setBudget(
      const BudgetCycle.calendar().idFor(DateTime.now()),
      5000000,
    );
    await getIt<RecurringRepository>().create(
      EntryDraft(
        type: TransactionType.expense,
        amount: Money.major(3500, Currency.pkr),
        accountId: bank,
        categoryId: food,
        occurredAt: now.add(const Duration(days: 20)),
        note: 'انٹرنیٹ بل',
      ),
      RecurrenceFrequency.monthly,
    );
    await getIt<ToPayRepository>().add(
      PlannedPaymentDraft(
        title: 'صدقہ',
        amount: Money.major(2400, Currency.pkr),
        dueOn: CalendarDay.of(DateTime.now()),
        note: 'مسجد',
      ),
    );
    final today = CalendarDay.of(DateTime.now());
    await getIt<WarrantiesRepository>().saveForTransaction(
      entryId,
      WarrantyDraft(item: 'فریج', start: today, months: 12),
    );
    warrantyId = await getIt<WarrantiesRepository>().add(
      WarrantyDraft(
        item: 'واشنگ مشین بہت لمبے نام کے ساتھ',
        shop: 'الفتح',
        start: today.addMonths(-23),
        months: 24,
        price: Money.major(65000, Currency.pkr),
        note: 'موٹر کی دس سال',
      ),
    );
    backupBytes = (await getIt<BackupService>().create()).bytes;
  }

  /// Every route, with what it needs.
  Map<String, Object? Function()> screens() => {
    Routes.home: () => null,
    Routes.transactions: () => null,
    Routes.reports: () => null,
    Routes.more: () => null,
    Routes.search: () => null,
    Routes.accounts: () => null,
    Routes.accountForm: () => null,
    Routes.entry(entryId): () => null,
    Routes.budgets: () => null,
    Routes.people: () => null,
    Routes.person(personId): () => null,
    Routes.recurring: () => null,
    Routes.toPay: () => null,
    Routes.warranties: () => null,
    Routes.warranty(warrantyId): () => null,
    Routes.addEntry: () => null,
    Routes.editEntry(entryId): () => null,
    Routes.backup: () => null,
    Routes.restore: () => (name: 'b.kharcha', bytes: backupBytes),
    Routes.importData: () => null,
    Routes.appLock: () => null,
    Routes.categories: () => null,
    Routes.about: () => null,
    Routes.privacy: () => null,
    Routes.feedbackInbox: () => null,
    Routes.welcome: () => null,
  };

  for (final urdu in [false, true]) {
    testWidgets('every screen at 320 dp and text ×2${urdu ? ' in Urdu' : ''}', (
      t,
    ) async {
      final found = <String, Set<String>>{};
      var current = '';
      final old = FlutterError.onError;
      FlutterError.onError = (d) {
        final text = d.toString();
        final m = RegExp(r'file:///[^\s]*/lib/([^\s:]+:\d+)').firstMatch(text);
        final by = m?.group(1) ?? '?';
        final what = d.exceptionAsString().split('\n').first;
        found.putIfAbsent(current, () => {}).add('$what  ←  $by');
      };
      t.view.physicalSize = const Size(320 * 3.0, 640 * 3.0);
      t.view.devicePixelRatio = 3;
      t.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(t.view.reset);
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await t.runAsync(seed);
      if (urdu) {
        await t.runAsync(() => getIt<LocaleCubit>().set(LocaleCubit.urdu));
      }
      await t.pumpWidget(const KharchaApp());
      await t.pumpAndSettle();
      for (final MapEntry(key: route, value: extra) in screens().entries) {
        current = route;
        final context = t.element(find.byType(GlassNavBar));
        if ([
          Routes.home,
          Routes.transactions,
          Routes.reports,
          Routes.more,
        ].contains(route)) {
          context.go(route);
        } else {
          unawaited(context.push(route, extra: extra()));
        }
        await waitFor(t, find.byType(Scaffold));
        for (var i = 0; i < 8; i++) {
          await t.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 30)),
          );
          await t.pump(const Duration(milliseconds: 100));
        }
        // Scroll through everything so lazily built rows lay out too.
        for (var i = 0; i < 12; i++) {
          final s = find.byType(Scrollable);
          if (s.evaluate().isEmpty) break;
          try {
            await t.drag(s.first, const Offset(0, -400), warnIfMissed: false);
          } catch (_) {}
          await t.pump(const Duration(milliseconds: 200));
        }
        context.go(Routes.home);
        await t.pump(const Duration(milliseconds: 500));
        await t.pump(const Duration(milliseconds: 500));
      }
      FlutterError.onError = old;
      final failures = [
        for (final MapEntry(:key, :value) in found.entries)
          for (final v in value) '$key: $v',
      ];
      expect(failures, isEmpty, reason: failures.join('\n'));
    });
  }
}
