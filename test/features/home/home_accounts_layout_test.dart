import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khaata_digital/app.dart';
import 'package:khaata_digital/core/app_refresh.dart';
import 'package:khaata_digital/core/di/injection.dart';
import 'package:khaata_digital/features/settings/domain/setting_key.dart';
import 'package:khaata_digital/features/settings/domain/settings_repository.dart';
import 'package:khaata_digital/features/settings/presentation/cubit/preference_cubits.dart';

import '../../helpers/test_app.dart';
import '../../helpers/test_db.dart';

/// Home's accounts: a scrolling row so Recent stays in view, or a grid,
/// remembered (DECISIONS #194; a user: "the scrolling was better, now I
/// can't see my recent transactions without scrolling").
void main() {
  setUp(() async {
    final db = await setUpTestApp();
    final l = TestLedger(db);
    for (final name in ['HBL', 'Meezan', 'JazzCash', 'Easypaisa']) {
      await l.account(name, opening: 100000);
    }
  });

  testWidgets('a row by default; the button switches and it is remembered', (
    t,
  ) async {
    t.view.physicalSize = const Size(1170, 2532);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(const KharchaApp());
    await t.pumpAndSettle();

    expect(find.byKey(const Key('homeAccountsRow')), findsOneWidget);
    expect(find.byKey(const Key('homeAccountsGrid')), findsNothing);
    expect(find.byTooltip('Show as a grid'), findsOneWidget);

    await t.tap(find.byKey(const Key('accountsLayout')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('homeAccountsGrid')), findsOneWidget);
    expect(find.byTooltip('Show in a row'), findsOneWidget);
    expect(
      await getIt<SettingsRepository>().read(SettingKey.homeAccountsGrid),
      'true',
    );

    // Read back on the next start.
    getIt<HomeAccountsGridCubit>().emit(false);
    await getIt<AppRefresh>().preferences();
    await t.pumpAndSettle();
    expect(find.byKey(const Key('homeAccountsGrid')), findsOneWidget);

    await t.tap(find.byKey(const Key('accountsLayout')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('homeAccountsRow')), findsOneWidget);
  });
}
