import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khaata_digital/app.dart';
import 'package:khaata_digital/core/di/injection.dart';
import 'package:khaata_digital/core/widgets/glass_nav_bar.dart';
import 'package:khaata_digital/features/feedback/data/firestore_feedback.dart';
import 'package:khaata_digital/features/feedback/domain/feedback.dart';
import 'package:khaata_digital/features/feedback/domain/feedback_thread.dart';
import 'package:khaata_digital/features/feedback/presentation/feedback_threads_cubit.dart';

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
    expect(
      find.text('Thanks! Our reply will show in More → Your messages.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('feedbackText')), findsNothing);
  });

  Future<void> send(WidgetTester t, String text) async {
    await t.tap(find.byKey(const Key('feedback-problem')));
    await t.enterText(find.byKey(const Key('feedbackText')), text);
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('feedbackSend')));
    await t.pumpAndSettle();
  }

  testWidgets('the team replies: a dot, Replied, and the user answers '
      '(DECISIONS #197)', (t) async {
    await openSheet(t);
    expect(find.byKey(const Key('messagesTile')), findsNothing);
    await send(t, 'Backup fails on my phone');
    final sent = (getIt<FeedbackSender>() as RecordingFeedback).sent.single;
    expect(sent.sender, hasLength(22), reason: 'a random key, to block');

    // Listed on More, nothing new yet.
    expect(find.byKey(const Key('messagesTile')), findsOneWidget);
    expect(find.byKey(const Key('messagesDot')), findsNothing);

    final team = getIt<FeedbackThreads>() as FakeFeedbackThreads;
    team.teamReplies('f1', 'Fixed in the next update, thanks!');
    await getIt<FeedbackThreadsCubit>().refresh();
    await t.pumpAndSettle();
    // Told once, when the app hears of it.
    expect(find.text('The Kharcha team replied'), findsOneWidget);
    expect(find.text('Open'), findsOneWidget);
    await t.pump(const Duration(seconds: 7));
    await t.pumpAndSettle();
    await getIt<FeedbackThreadsCubit>().refresh();
    await t.pumpAndSettle();
    expect(find.text('The Kharcha team replied'), findsNothing);
    expect(find.byKey(const Key('messagesDot')), findsOneWidget);
    expect(find.byKey(const Key('navDot-More')), findsOneWidget);

    await revealAndTap(t, find.byKey(const Key('messagesTile')));
    await t.pumpAndSettle();
    expect(find.text('Backup fails on my phone'), findsOneWidget);
    expect(find.text('Fixed in the next update, thanks!'), findsOneWidget);
    expect(
      find.byKey(const Key('step-on-2')),
      findsOneWidget,
      reason: 'Replied',
    );
    expect(find.byKey(const Key('step-on-3')), findsNothing);
    // Seen: the dots go.
    expect(find.byKey(const Key('navDot-More')), findsNothing);
    expect(find.byKey(const Key('threadUnread')), findsNothing);

    await revealAndTap(t, find.byKey(const Key('reply-f1')));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('replyText')), 'Thank you!');
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('replySend')));
    await t.pumpAndSettle();
    expect(find.text('Thank you!'), findsOneWidget);
    expect(team.statuses['f1']!.userCount, 1);

    // Too soon for another.
    await revealAndTap(t, find.byKey(const Key('reply-f1')));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('replyText')), 'And one more');
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('replySend')));
    await t.pumpAndSettle();
    expect(
      find.text('Please wait a few seconds before replying again.'),
      findsOneWidget,
    );
    expect(team.statuses['f1']!.userCount, 1);

    // Marked fixed: the last step lights up and it's news again.
    team.resolve('f1', Resolution.fixed);
    await getIt<FeedbackThreadsCubit>().refresh();
    await t.pumpAndSettle();
    expect(find.byKey(const Key('step-on-3')), findsOneWidget);
    // Already on Your messages: no toast.
    expect(find.text("There's an update on your message"), findsNothing);
    expect(find.text('Fixed'), findsOneWidget);
    expect(find.byKey(const Key('threadUnread')), findsOneWidget);
  });

  testWidgets('a few messages an hour, and not the same one twice', (t) async {
    await openSheet(t);
    await send(t, 'One');
    await revealAndTap(t, find.byKey(const Key('feedbackTile')));
    await send(t, 'one ');
    expect(find.text("You've already sent this message."), findsOneWidget);
    expect(
      find.byKey(const Key('feedbackText')),
      findsOneWidget,
      reason: 'kept',
    );
    await send(t, 'Two');
    await revealAndTap(t, find.byKey(const Key('feedbackTile')));
    await send(t, 'Three');
    await revealAndTap(t, find.byKey(const Key('feedbackTile')));
    await send(t, 'Four');
    expect(
      find.text(
        "You've sent a few messages already. Please try again a little later.",
      ),
      findsOneWidget,
    );
    expect((getIt<FeedbackSender>() as RecordingFeedback).sent, hasLength(3));
  });

  testWidgets('Open on the reply toast goes to Your messages', (t) async {
    await openSheet(t);
    await send(t, 'Export to Excel?');
    await t.pump(const Duration(seconds: 7));
    await t.pumpAndSettle();
    (getIt<FeedbackThreads>() as FakeFeedbackThreads).teamReplies(
      'f1',
      'Yes: More → Backup & data → Export.',
    );
    await getIt<FeedbackThreadsCubit>().refresh();
    await t.pumpAndSettle();
    await t.tap(find.text('Open'));
    await t.pumpAndSettle();
    expect(find.text('Your messages'), findsWidgets);
    expect(find.text('Yes: More → Backup & data → Export.'), findsOneWidget);
    expect(find.byKey(const Key('navDot-More')), findsNothing);
  });
}
