import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/injection.dart';
import '../../../core/telemetry/telemetry.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/context_x.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/pill_button.dart';
import '../../settings/data/diagnostics.dart';
import '../../settings/presentation/cubit/locale_cubit.dart';
import '../../settings/presentation/cubit/preference_cubits.dart';
import '../domain/feedback.dart';
import 'email_us.dart';
import 'feedback_threads_cubit.dart';
import '../domain/feedback_thread.dart';

/// Send feedback (DECISIONS #182; a user asked for a quick way to reach
/// us): an idea, a problem or anything else, saved to Firestore, or by
/// email for anyone who'd rather.
Future<void> showFeedbackSheet(BuildContext context) => showAppSheet<void>(
  context,
  name: 'feedback',
  title: context.l10n.sendFeedback,
  builder: (_) => const _FeedbackSheet(),
);

class _FeedbackSheet extends StatefulWidget {
  const _FeedbackSheet();

  @override
  State<_FeedbackSheet> createState() => _FeedbackSheetState();
}

class _FeedbackSheetState extends State<_FeedbackSheet> {
  final _text = TextEditingController();
  final _contact = TextEditingController();
  var _kind = FeedbackKind.idea;
  bool _busy = false;

  @override
  void dispose() {
    _text.dispose();
    _contact.dispose();
    super.dispose();
  }

  String _kindName(FeedbackKind k) => switch (k) {
    FeedbackKind.idea => context.l10n.feedbackIdea,
    FeedbackKind.problem => context.l10n.feedbackProblem,
    FeedbackKind.other => context.l10n.other,
  };

  Future<void> _send() async {
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final language = context.read<LocaleCubit>().state.languageCode;
    final country = context.read<CountryCubit>().state.code;
    final threads = getIt<FeedbackThreadsCubit>();
    final text = _text.text.trim();
    // A few an hour, and not the same words twice (#197).
    switch (await threads.hold(text)) {
      case FeedbackHold.tooMany:
        return messenger.toast(l.feedbackTooMany);
      case FeedbackHold.duplicate:
        return messenger.toast(l.feedbackDuplicate);
      case null:
    }
    setState(() => _busy = true);
    try {
      final (:result, :id) = await getIt<FeedbackSender>().send(
        FeedbackMessage(
          kind: _kind,
          text: text,
          contact: _contact.text.trim(),
          sender: await threads.sender(),
          appVersion: await getIt<Diagnostics>().appVersion(),
          system:
              '${Platform.operatingSystem} '
              '${Platform.operatingSystemVersion}',
          language: language,
          country: country,
        ),
      );
      getIt<Telemetry>().event('feedback_sent', {
        'kind': _kind.name,
        'result': result.name,
      });
      await threads.sent(id, _kind, text);
      if (mounted) Navigator.pop(context);
      messenger.toast(
        result == FeedbackResult.sent ? l.feedbackThanks : l.feedbackQueued,
      );
    } catch (_) {
      messenger.toast(l.feedbackFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _email() async {
    final subject = context.l10n.feedbackSubject(_kindName(_kind));
    await emailUs(context, subject: subject, message: _text.text.trim());
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        0,
        AppSpacing.xl,
        AppSpacing.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l.feedbackIntro,
            style: context.text.bodyMedium!.copyWith(color: c.inkMuted),
          ),
          const SizedBox(height: AppSpacing.l),
          Wrap(
            spacing: AppSpacing.s,
            runSpacing: AppSpacing.s,
            children: [
              for (final (k, icon) in [
                (FeedbackKind.idea, AppIcons.idea),
                (FeedbackKind.problem, AppIcons.bug),
                (FeedbackKind.other, AppIcons.chat),
              ])
                PillButton(
                  key: Key('feedback-${k.name}'),
                  icon: icon,
                  label: _kindName(k),
                  selected: _kind == k,
                  onTap: () => setState(() => _kind = k),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.l),
          TextField(
            key: const Key('feedbackText'),
            controller: _text,
            autofocus: true,
            minLines: 4,
            maxLines: 8,
            maxLength: 2000,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              hintText: l.feedbackMessageHint,
              counterText: '',
            ),
          ),
          const SizedBox(height: AppSpacing.m),
          TextField(
            key: const Key('feedbackContact'),
            controller: _contact,
            maxLength: 100,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              labelText: l.feedbackContact,
              counterText: '',
            ),
          ),
          const SizedBox(height: AppSpacing.m),
          Text(l.feedbackWhatsSent, style: context.text.bodySmall),
          const SizedBox(height: AppSpacing.l),
          ValueListenableBuilder(
            valueListenable: _text,
            builder: (context, text, _) => FilledButton(
              key: const Key('feedbackSend'),
              onPressed: _busy || text.text.trim().isEmpty ? null : _send,
              child: _busy
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l.feedbackSend),
            ),
          ),
          const SizedBox(height: AppSpacing.s),
          TextButton(
            key: const Key('feedbackEmail'),
            onPressed: _busy ? null : _email,
            child: Text(l.feedbackEmail),
          ),
        ],
      ),
    );
  }
}
