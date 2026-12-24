import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khaata_digital/app.dart';
import 'package:khaata_digital/core/di/injection.dart';
import 'package:khaata_digital/core/widgets/glass_nav_bar.dart';
import 'package:khaata_digital/features/promo/data/firestore_promoted_apps.dart';
import 'package:khaata_digital/features/promo/domain/promoted_app.dart';

import '../../helpers/test_app.dart';
import '../../helpers/ui.dart';

/// "More apps from us" on More, from Firestore (DECISIONS #191).
void main() {
  const play = 'https://play.google.com/store/apps/details?id=';
  const tasbeeh = PromotedApp(
    id: 'tasbeeh',
    names: {'en': 'Tasbeeh Counter', 'ur': 'تسبیح'},
    taglines: {'en': 'Count dhikr, even offline'},
    android: '${play}com.example.tasbeeh',
    order: 2,
  );
  const split = PromotedApp(
    id: 'split',
    names: {'en': 'Split Bills'},
    android: '${play}com.example.split',
    ios: 'https://apps.apple.com/app/id1',
    order: 1,
  );

  group('which apps are listed', () {
    test('in order, English when the language is missing', () {
      final shown = PromotedApp.shown([tasbeeh, split], ios: false);
      expect(shown.map((a) => a.id), ['split', 'tasbeeh']);
      expect(tasbeeh.name('ur'), 'تسبیح');
      expect(tasbeeh.name('hi'), 'Tasbeeh Counter');
      expect(split.tagline('en'), '');
    });

    test('hidden, nameless, no page for this phone, or Kharcha: left out', () {
      const hidden = PromotedApp(
        id: 'h',
        names: {'en': 'Hidden'},
        android: '${play}x',
        visible: false,
      );
      const nameless = PromotedApp(id: 'n', names: {}, android: '${play}y');
      const self = PromotedApp(
        id: 'k',
        names: {'en': 'Kharcha'},
        android: '$play${PromotedApp.self}',
      );
      const notWeb = PromotedApp(
        id: 'j',
        names: {'en': 'Odd'},
        android: 'javascript:alert(1)',
      );
      final all = [tasbeeh, split, hidden, nameless, self, notWeb];
      expect(PromotedApp.shown(all, ios: false).map((a) => a.id), [
        'split',
        'tasbeeh',
      ]);
      expect(PromotedApp.shown(all, ios: true).map((a) => a.id), ['split']);
    });

    test('reads a Firestore document, forgiving what is malformed', () {
      final a = PromotedApp.fromMap('x', {
        'name': {'en': 'Habits', 'ur': 5},
        'tagline': 'Daily streaks',
        'android': ' ${play}h ',
        'order': 3.0,
        'visible': 'yes',
      });
      expect(a.names, {'en': 'Habits'});
      expect(a.tagline('ur'), 'Daily streaks');
      expect(a.android, '${play}h');
      expect((a.order, a.visible), (3, true));
    });
  });

  testWidgets('More lists them and a tap opens the store page', (t) async {
    await setUpTestApp();
    final apps = getIt<PromotedApps>() as FakePromotedApps;
    t.view.physicalSize = const Size(1170, 2532);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(const KharchaApp());
    await t.pumpAndSettle();
    await t.tap(
      find.descendant(
        of: find.byType(GlassNavBar),
        matching: find.text('More'),
      ),
    );
    await t.pumpAndSettle();
    expect(find.byKey(const Key('moreApps')), findsNothing);

    apps.apps = [tasbeeh, split];
    await t.pumpAndSettle();
    final row = find.byKey(const Key('moreApp-tasbeeh'));
    await reveal(t, row);
    expect(find.text('More apps from us'), findsOneWidget);
    expect(find.text('Count dhikr, even offline'), findsOneWidget);
    await t.tap(row);
    expect(apps.opened, ['${play}com.example.tasbeeh']);

    apps.apps = [];
    await t.pumpAndSettle();
    expect(find.byKey(const Key('moreApps')), findsNothing);
  });
}
