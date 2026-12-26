import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:khaata_digital/app.dart';
import 'package:khaata_digital/core/router/routes.dart';
import 'package:khaata_digital/core/widgets/glass_nav_bar.dart';

import 'helpers/test_app.dart';

/// Sheets clear the phone's navigation bar and grow with large text (DECISIONS
/// #195; a user email with screenshots: Save cut off at the bottom of "Add
/// something to pay"; Add account's icons clipped top and bottom).
void main() {
  const navBar = 48.0;

  Future<void> start(WidgetTester t) async {
    await setUpTestApp();
    t.view.physicalSize = const Size(360 * 3.0, 740 * 3.0);
    t.view.devicePixelRatio = 3;
    // Edge to edge (Android 15+): the navigation bar sits over the app.
    t.view.padding = const FakeViewPadding(bottom: navBar * 3);
    t.view.viewPadding = const FakeViewPadding(bottom: navBar * 3);
    t.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await t.pumpWidget(const KharchaApp());
    await t.pumpAndSettle();
  }

  void clearsNavBar(WidgetTester t, Finder f) {
    final bottom = t.getRect(f).bottom;
    expect(bottom, lessThanOrEqualTo(740 - navBar), reason: '$f under the bar');
  }

  testWidgets('Save on Add something to pay is above the navigation bar', (
    t,
  ) async {
    await start(t);
    unawaited(t.element(find.byType(GlassNavBar)).push(Routes.toPay));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('addToPay')));
    await t.pumpAndSettle();
    await t.ensureVisible(find.byKey(const Key('toPaySave')));
    await t.pumpAndSettle();
    clearsNavBar(t, find.byKey(const Key('toPaySave')));
    expect(t.takeException(), isNull);
  });

  testWidgets('Save on Add warranty is above the navigation bar', (t) async {
    await start(t);
    unawaited(t.element(find.byType(GlassNavBar)).push(Routes.warranties));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('addWarranty')));
    await t.pumpAndSettle();
    await t.ensureVisible(find.byKey(const Key('warrantySave')));
    await t.pumpAndSettle();
    clearsNavBar(t, find.byKey(const Key('warrantySave')));
    expect(t.takeException(), isNull);
  });

  testWidgets('the five Add more tiles fit, or wrap, at large text', (t) async {
    await start(t);
    await t.tap(find.bySemanticsLabel('Add'));
    await t.pumpAndSettle();
    await t.ensureVisible(find.byKey(const Key('warrantyChip')));
    await t.pumpAndSettle();
    for (final key in ['receiptChip', 'tagsChip', 'splitChip', 'repeatChip']) {
      expect(find.byKey(Key(key)), findsOneWidget);
    }
    // At ×1.3 on a 360 dp phone they wrap into rows of three.
    expect(
      t.getRect(find.byKey(const Key('warrantyChip'))).top,
      greaterThan(t.getRect(find.byKey(const Key('receiptChip'))).bottom),
    );
    await t.tap(find.byKey(const Key('warrantyChip')));
    await t.pumpAndSettle();
    await t.ensureVisible(find.byKey(const Key('warrantyDone')));
    await t.pumpAndSettle();
    clearsNavBar(t, find.byKey(const Key('warrantyDone')));
    expect(t.takeException(), isNull);
  });

  testWidgets('Add account shows every icon and label whole', (t) async {
    await start(t);
    unawaited(t.element(find.byType(GlassNavBar)).push(Routes.accounts));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('addAccount')));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull, reason: 'no clipped cells');
    await t.ensureVisible(find.byKey(const Key('preset-custom')));
    await t.pumpAndSettle();
    clearsNavBar(t, find.byKey(const Key('preset-custom')));
    expect(t.takeException(), isNull);
  });
}
