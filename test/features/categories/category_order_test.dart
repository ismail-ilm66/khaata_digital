import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:khaata_digital/app.dart';
import 'package:khaata_digital/core/router/routes.dart';
import 'package:khaata_digital/core/widgets/app_icons.dart';
import 'package:khaata_digital/core/widgets/glass_nav_bar.dart';
import 'package:khaata_digital/features/categories/domain/category_kind.dart';
import 'package:khaata_digital/features/settings/domain/setting_key.dart';
import 'package:khaata_digital/features/transactions/domain/transaction_type.dart';
import 'package:khaata_digital/features/transactions/presentation/form/transaction_form_bloc.dart';

import '../../helpers/test_app.dart';
import '../../helpers/test_db.dart';
import '../../helpers/test_repos.dart';

/// A Play review: "allow managing categories, like moving the most used
/// ones (grocery, fuel) to the top" (DECISIONS #211).
void main() {
  test(
    'Your order: adding an entry follows it, not how often each is used',
    () async {
      final r = TestRepos();
      addTearDown(r.db.close);
      final cats = await r.db.categoriesDao.active(kind: CategoryKind.expense);
      final first = cats.first, busy = cats.last;
      final cash = await TestLedger(r.db).account('Wallet A');
      for (var i = 0; i < 3; i++) {
        await TestLedger(r.db).expense(cash, 100, categoryId: busy.id);
      }

      Future<List<String>> quick() async {
        final bloc = r.formBloc()
          ..add(const FormStarted(type: TransactionType.expense));
        final s = await bloc.stream.firstWhere(
          (s) => s.status == FormStatus.ready,
        );
        await bloc.close();
        return [for (final c in s.quickCategories) c.id];
      }

      expect((await quick()).first, busy.id, reason: 'most used first');
      await r.settings.write(SettingKey.categoriesByUse, 'false');
      expect((await quick()).first, first.id, reason: 'your order');
    },
  );

  testWidgets('Categories: Sort brings the drag handles for your own order', (
    t,
  ) async {
    await t.runAsync(setUpTestApp);
    t.view.physicalSize = const Size(1170, 2532);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(const KharchaApp());
    await t.pumpAndSettle();
    unawaited(t.element(find.byType(GlassNavBar)).push(Routes.categories));
    await t.pumpAndSettle();

    expect(find.byIcon(AppIcons.dragHandle), findsNothing);
    await t.tap(find.byKey(const Key('categoriesByUse')));
    await t.pumpAndSettle();
    expect(
      find.text('Categories you use most come first when you add an entry'),
      findsOneWidget,
    );
    await t.tap(find.text('Your order'));
    await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await t.pumpAndSettle();
    expect(find.byIcon(AppIcons.dragHandle), findsWidgets);
  });
}
