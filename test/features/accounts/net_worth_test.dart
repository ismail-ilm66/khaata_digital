import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khaata_digital/app.dart';
import 'package:khaata_digital/core/di/injection.dart';
import 'package:khaata_digital/core/money/currency.dart';
import 'package:khaata_digital/core/money/money.dart';
import 'package:khaata_digital/core/widgets/amount_text.dart';
import 'package:khaata_digital/core/widgets/app_switch.dart';
import 'package:khaata_digital/features/people/domain/person.dart';
import 'package:khaata_digital/features/settings/domain/setting_key.dart';
import 'package:khaata_digital/features/settings/domain/settings_repository.dart';
import 'package:khaata_digital/features/settings/presentation/cubit/preference_cubits.dart';

import '../../helpers/test_app.dart';
import '../../helpers/test_db.dart';

Money rs(int r) => Money.major(r, Currency.pkr);
Money usd(int r) => Money.major(r, Currency.of('USD'));

/// Net worth counts loans both ways unless the user turns it off
/// (DECISIONS #185; owner email: Hysab Kytab counted what people owe).
void main() {
  test('adds what people owe you and takes off what you owe', () {
    const people = PeopleOverview(people: [], receivable: {}, payable: {});
    expect(people.addedTo({Currency.pkr: rs(100)}), {Currency.pkr: rs(100)});
    expect(people.anyOwed, isFalse);

    final owed = PeopleOverview(
      people: const [],
      receivable: {Currency.pkr: rs(5000)},
      payable: {Currency.pkr: rs(1200), Currency.of('USD'): usd(50)},
    );
    expect(owed.anyOwed, isTrue);
    expect(owed.addedTo({Currency.pkr: rs(10000)}), {
      Currency.pkr: rs(13800),
      Currency.of('USD'): -usd(50),
    });

    // A currency only loans brought in, netting to nothing, isn't shown.
    final even = PeopleOverview(
      people: const [],
      receivable: {Currency.of('USD'): usd(50)},
      payable: {Currency.of('USD'): usd(50)},
    );
    expect(even.addedTo({Currency.pkr: rs(0)}), {Currency.pkr: rs(0)});
  });

  testWidgets('loans are left out until the switch on Accounts adds them', (
    t,
  ) async {
    final db = await setUpTestApp();
    final cash = (await db.accountsDao.balances()).single.account.id;
    await TestLedger(db).income(cash, rs(10000).minor);
    final people = getIt<PeopleRepository>();
    await people.create('Ali', opening: rs(5000));
    await people.create('Sara', opening: -rs(1200));

    t.view.physicalSize = const Size(1170, 2532);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(const KharchaApp());
    await t.pumpAndSettle();

    Money netWorth() =>
        t.widget<AmountText>(find.byKey(const Key('netWorth'))).money;
    expect(netWorth(), rs(10000), reason: 'off by default');

    await t.tap(find.byKey(const Key('homeNetWorth')));
    await t.pumpAndSettle();
    final toggle = find.descendant(
      of: find.byKey(const Key('netWorthLoans')),
      matching: find.byType(AppSwitch),
    );
    await t.ensureVisible(toggle);
    await t.tap(toggle);
    await t.pumpAndSettle();
    expect(getIt<NetWorthLoansCubit>().state, isTrue);
    expect(
      await getIt<SettingsRepository>().read(SettingKey.netWorthLoans),
      'true',
    );

    Navigator.of(t.element(find.byKey(const Key('netWorthLoans')))).pop();
    await t.pumpAndSettle();
    expect(netWorth(), rs(13800));
  });
}
