import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khaata_digital/app.dart';
import 'package:khaata_digital/core/di/injection.dart';
import 'package:khaata_digital/core/update/app_update.dart';

import '../helpers/test_app.dart';

/// Old builds are retired from Remote Config; offline never blocks
/// (DECISIONS #154).
void main() {
  group('the rule', () {
    test('blocks only below a minimum fetched this launch', () {
      expect(mustUpdate(build: 7, minimum: 8), isTrue);
      expect(mustUpdate(build: 8, minimum: 8), isFalse);
      expect(mustUpdate(build: 9, minimum: 8), isFalse);
      expect(mustUpdate(build: 7, minimum: 0), isFalse, reason: 'default');
      expect(mustUpdate(build: 7, minimum: null), isFalse, reason: 'offline');
    });
  });

  group('the gate', () {
    late NoAppUpdate update;

    setUp(() async {
      await setUpTestApp();
      update = getIt<AppUpdate>() as NoAppUpdate;
    });

    Future<void> start(WidgetTester t) async {
      t.view.physicalSize = const Size(1170, 2532);
      t.view.devicePixelRatio = 3;
      addTearDown(t.view.reset);
      await t.pumpWidget(const KharchaApp());
      await t.pumpAndSettle();
    }

    testWidgets('a supported build never sees it', (t) async {
      await start(t);
      expect(find.byKey(const Key('updateGate')), findsNothing);
      expect(update.started, 0);
    });

    testWidgets('a retired build is covered and sent to update', (t) async {
      update.tooOld = true;
      await start(t);
      expect(find.byKey(const Key('updateGate')), findsOneWidget);
      expect(find.text('Time to update Kharcha'), findsOneWidget);
      expect(update.started, 1, reason: "Play's update opens at once");

      await t.tap(find.byKey(const Key('updateNow')));
      await t.pump();
      expect(update.started, 2);
    });
  });
}
