import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../core/widgets/feedback.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/context_x.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/page_scaffold.dart';
import '../../../core/widgets/surface_card.dart';
import '../domain/feedback.dart';
import '../domain/feedback_thread.dart';
import 'feedback_threads_cubit.dart';

/// Your messages (DECISIONS #197): each message sent from Send feedback as
/// a card with where it stands (Sent → Seen → Replied → Fixed / Added /
/// Done), the conversation so far, and Reply. Opening it clears the dot.
class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final cubit = context.read<FeedbackThreadsCubit>();
    await cubit.refresh();
    for (final t in cubit.state.threads) {
      if (t.status.teamCount + t.status.userCount > 0) {
        unawaited(cubit.loadMessages(t.id));
      }
    }
    await cubit.readAll();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final state = context.watch<FeedbackThreadsCubit>().state;
    return PageScaffold(
      title: l.yourMessages,
      onRefresh: _load,
      slivers: [
        if (state.threads.isEmpty)
          SliverToBoxAdapter(
            child: EmptyState(
              icon: AppIcons.feedback,
              title: l.noMessages,
              message: l.noMessagesBody,
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
            sliver: SliverList.separated(
              itemCount: state.threads.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.m),
              itemBuilder: (context, i) {
                final t = state.threads[i];
                return _ThreadCard(
                  key: Key('thread-${t.id}'),
                  thread: t,
                  messages: state.messages[t.id] ?? const [],
                );
              },
            ),
          ),
      ],
    );
  }
}

class _ThreadCard extends StatelessWidget {
  const _ThreadCard({super.key, required this.thread, required this.messages});

  final FeedbackThread thread;
  final List<ThreadMessage> messages;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final kind = switch (thread.kind) {
      FeedbackKind.idea => l.feedbackIdea,
      FeedbackKind.problem => l.feedbackProblem,
      FeedbackKind.other => l.other,
    };
    // One block: SurfaceCard divides its children into rows.
    return SurfaceCard(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                _Chip(
                  label: kind,
                  color: thread.kind == FeedbackKind.problem
                      ? c.danger
                      : c.brand,
                ),
                const SizedBox(width: AppSpacing.s),
                Expanded(
                  child: Text(
                    DateFormat.MMMd(locale).format(thread.sentAt),
                    style: context.text.bodySmall,
                  ),
                ),
                if (thread.unread)
                  Container(
                    key: const Key('threadUnread'),
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: c.danger,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.s),
            Text(thread.text, style: context.text.bodyMedium),
            const SizedBox(height: AppSpacing.m),
            _Steps(thread: thread),
            for (final m in messages) ...[
              const SizedBox(height: AppSpacing.s),
              _Bubble(message: m, locale: locale),
            ],
            const SizedBox(height: AppSpacing.s),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                key: Key('reply-${thread.id}'),
                // Lines up with the text above.
                style: TextButton.styleFrom(
                  padding: const EdgeInsetsDirectional.only(end: AppSpacing.m),
                ),
                icon: const Icon(AppIcons.chat, size: 18),
                label: Text(l.replyAction),
                onPressed: () => _reply(context),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _reply(BuildContext context) async {
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    if (thread.full) return messenger.toast(l.replyFull);
    final cubit = context.read<FeedbackThreadsCubit>();
    final text = await showAppSheet<String>(
      context,
      title: l.replyAction,
      name: 'feedback_reply',
      builder: (_) => const _ReplySheet(),
    );
    if (text == null || text.isEmpty) return;
    final hold = await cubit.reply(thread.id, text);
    switch (hold) {
      case null:
        return;
      case ReplyHold.offline:
        messenger.toast(l.feedbackQueued);
      case ReplyHold.full:
        messenger.toast(l.replyFull);
      case ReplyHold.tooSoon:
        messenger.toast(l.replyTooSoon);
      case ReplyHold.refused:
        messenger.toast(l.replyRefused);
    }
  }
}

/// Sent → Seen → Replied → Fixed / Added / Done: reached steps in green.
class _Steps extends StatelessWidget {
  const _Steps({required this.thread});

  final FeedbackThread thread;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final s = thread.status;
    final last = switch (s.resolution) {
      Resolution.fixed => l.stepFixed,
      Resolution.added => l.stepAdded,
      Resolution.closed => l.stepClosed,
      null => switch (thread.kind) {
        FeedbackKind.problem => l.stepFixed,
        FeedbackKind.idea => l.stepAdded,
        FeedbackKind.other => l.stepDone,
      },
    };
    final steps = [
      (l.stepSent, true),
      (l.stepSeen, s.seen || s.teamCount > 0),
      (l.stepReplied, s.teamCount > 0),
      (last, s.done),
    ];
    Widget line(bool on, {bool hidden = false}) => Expanded(
      child: Container(
        height: 2,
        color: hidden ? null : (on ? c.brand : c.line),
      ),
    );
    // Each step a column: its dot joined to the next by a line, the label
    // centred underneath, so long words in any language stay put.
    return Row(
      key: const Key('threadSteps'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < steps.length; i++)
          Expanded(
            child: Column(
              children: [
                Row(
                  children: [
                    line(steps[i].$2, hidden: i == 0),
                    AnimatedContainer(
                      duration: AppMotion.base,
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: steps[i].$2 ? c.brand : c.line,
                      ),
                    ),
                    line(
                      i + 1 < steps.length && steps[i + 1].$2,
                      hidden: i == steps.length - 1,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  steps[i].$1,
                  key: steps[i].$2 ? Key('step-on-$i') : null,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: context.text.labelSmall!.copyWith(
                    color: steps[i].$2 ? c.ink : c.inkMuted,
                    fontWeight: steps[i].$2 ? FontWeight.w700 : null,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message, required this.locale});

  final ThreadMessage message;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final at = message.at;
    final who = message.team ? l.kharchaTeam : l.messageYou;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.m),
      decoration: BoxDecoration(
        color: message.team ? c.brand.withValues(alpha: 0.10) : c.surfaceMuted,
        borderRadius: BorderRadius.circular(AppRadii.m),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            at == null
                ? who
                : '$who · ${DateFormat.MMMd(locale).add_jm().format(at.toLocal())}',
            style: context.text.labelSmall!.copyWith(
              color: message.team ? c.brand : c.inkMuted,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(message.text, style: context.text.bodyMedium),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s, vertical: 2),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(999),
    ),
    child: Text(
      label,
      style: context.text.labelSmall!.copyWith(
        color: color,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

class _ReplySheet extends StatefulWidget {
  const _ReplySheet();

  @override
  State<_ReplySheet> createState() => _ReplySheetState();
}

class _ReplySheetState extends State<_ReplySheet> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        0,
        AppSpacing.xl,
        AppSpacing.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            key: const Key('replyText'),
            controller: _text,
            autofocus: true,
            minLines: 3,
            maxLines: 6,
            maxLength: 1000,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(hintText: l.replyHint),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: AppSpacing.m),
          FilledButton(
            key: const Key('replySend'),
            onPressed: _text.text.trim().isEmpty
                ? null
                : () => Navigator.pop(context, _text.text.trim()),
            child: Text(l.feedbackSend),
          ),
        ],
      ),
    );
  }
}
