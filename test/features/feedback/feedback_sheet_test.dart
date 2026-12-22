import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khaata_digital/app.dart';
import 'package:khaata_digital/core/di/injection.dart';
import 'package:khaata_digital/core/widgets/glass_nav_bar.dart';
import 'package:khaata_digital/features/feedback/data/firestore_feedback.dart';
import 'package:khaata_digital/features/feedback/domain/feedback.dart';

import '../../helpers/test_app.dart';
import '../../helpers/ui.dart';

/// Send feedback from More (DECISIONS #182; a user's email).
void main() {
  setUp(setUpTestApp);

  Future<void> openSheet(WidgetTester t) async {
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
    await revealAndTap(t, find.byKey(const Key('feedbackTile')));
  }

  testWidgets('send a problem with a contact', (t) async {
    await openSheet(t);
    final send = find.byKey(const Key('feedbackSend'));
    expect(t.widget<FilledButton>(send).onPressed, isNull, reason: 'empty');

    await t.tap(find.byKey(const Key('feedback-problem')));
    await t.enterText(
      find.byKey(const Key('feedbackText')),
      '  Please add PDF export for each account  ',
    );
    await t.enterText(
      find.byKey(const Key('feedbackContact')),
      'me@example.com',
    );
    await t.pumpAndSettle();
    await t.tap(send);
    await t.pumpAndSettle();

    final m = (getIt<FeedbackSender>() as RecordingFeedback).sent.single;
    expect(m.kind, FeedbackKind.problem);
    expect(m.text, 'Please add PDF export for each account');
    expect(m.contact, 'me@example.com');
    expect(m.appVersion, 'test');
    expect(m.language, 'en');
    expect(m.country, 'PK');
    expect(find.text('Thanks! We read every message.'), findsOneWidget);
    expect(find.byKey(const Key('feedbackText')), findsNothing);
  });
}
