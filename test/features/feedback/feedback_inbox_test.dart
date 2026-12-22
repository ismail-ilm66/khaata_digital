import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:khaata_digital/app.dart';
import 'package:khaata_digital/core/di/injection.dart';
import 'package:khaata_digital/core/router/routes.dart';
import 'package:khaata_digital/core/widgets/glass_nav_bar.dart';
import 'package:khaata_digital/features/feedback/data/firebase_inbox.dart';
import 'package:khaata_digital/features/feedback/domain/feedback.dart';

import '../../helpers/test_app.dart';

/// The team's feedback inbox (DECISIONS #184).
void main() {
  late MemoryFeedbackInbox inbox;

  FeedbackItem item(String id, FeedbackKind kind, String text) => FeedbackItem(
    id: id,
    createdAt: DateTime(2026, 12, 22, 10),
    message: FeedbackMessage(
      kind: kind,
      text: text,
      contact: id == 'a' ? '03001234567' : '',
      appVersion: '1.0.11 (17)',
      system: 'android 15',
      language: 'ur',
      country: 'PK',
    ),
  );

  setUp(() async {
    await setUpTestApp();
    inbox = getIt<FeedbackInbox>() as MemoryFeedbackInbox
      ..add(item('a', FeedbackKind.idea, 'PDF for each account'))
      ..add(item('b', FeedbackKind.problem, 'Backup failed'));
  });

  Future<void> start(WidgetTester t) async {
    t.view.physicalSize = const Size(1170, 2532);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(const KharchaApp());
    await t.pumpAndSettle();
  }

  testWidgets('seven taps on the version in About open it', (t) async {
    await start(t);
    unawaited(t.element(find.byType(GlassNavBar)).push(Routes.about));
    await t.pumpAndSettle();
    for (var i = 0; i < 6; i++) {
      await t.tap(find.byKey(const Key('aboutHeadline')));
      await t.pump(const Duration(milliseconds: 100));
    }
    await t.pumpAndSettle();
    expect(find.text('Feedback inbox'), findsNothing);
    await t.tap(find.byKey(const Key('aboutHeadline')));
    await t.pumpAndSettle();
    expect(find.text('Feedback inbox'), findsOneWidget);
  });

  testWidgets('sign in, filter, mark done', (t) async {
    await start(t);
    unawaited(t.element(find.byType(GlassNavBar)).push(Routes.feedbackInbox));
    await t.pumpAndSettle();
    expect(find.text('PDF for each account'), findsNothing);

    await t.tap(find.byKey(const Key('inboxSignIn')));
    await t.pumpAndSettle();
    expect(find.text('admin@example.com'), findsOneWidget);
    expect(find.text('2 messages · 2 not done'), findsOneWidget);
    expect(find.text('PDF for each account'), findsOneWidget);
    expect(find.text('03001234567'), findsOneWidget);

    await t.tap(find.byKey(const Key('inbox-problem')));
    await t.pumpAndSettle();
    expect(find.text('PDF for each account'), findsNothing);
    expect(find.text('Backup failed'), findsOneWidget);

    await t.tap(find.byKey(const Key('done-b')));
    await t.pumpAndSettle();
    expect(find.text('Backup failed'), findsNothing, reason: 'done is hidden');
    expect(find.text('2 messages · 1 not done'), findsOneWidget);
    await t.tap(find.byKey(const Key('inboxHideDone')));
    await t.pumpAndSettle();
    expect(find.text('Backup failed'), findsOneWidget);
  });

  testWidgets('an account that isn\'t an admin is told so', (t) async {
    inbox.admin = false;
    await start(t);
    unawaited(t.element(find.byType(GlassNavBar)).push(Routes.feedbackInbox));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('inboxSignIn')));
    await t.pumpAndSettle();
    expect(find.text("This account can't read feedback"), findsOneWidget);
    await t.tap(find.text('Sign out'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('inboxSignIn')), findsOneWidget);
  });
}
