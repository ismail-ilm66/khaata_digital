import 'package:flutter/material.dart';

import '../../../core/di/injection.dart';
import '../../../core/l10n/date_labels.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/context_x.dart';
import '../../../core/widgets/amount_text.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/page_scaffold.dart';
import '../../../core/widgets/surface_card.dart';
import '../../../core/widgets/tinted_badge.dart';
import '../../categories/domain/category.dart';
import '../../categories/domain/category_kind.dart';
import '../../categories/presentation/category_badge.dart';
import '../../transactions/domain/transaction_type.dart';
import '../domain/recurrence.dart';
import '../domain/recurring_rule.dart';
import '../../../core/widgets/watch.dart';
import '../../../core/widgets/fit_end.dart';

/// Recurring bills and payments: what repeats, when it's next, reminders.
class RecurringScreen extends StatelessWidget {
  const RecurringScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Watch<List<RecurringRuleView>>(
      getIt<RecurringRepository>().watchAll,
      builder: (context, rules) {
        return PageScaffold(
          title: l.recurring,
          slivers: [
            if (rules != null && rules.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  icon: AppIcons.recurring.filled,
                  title: l.noRecurring,
                  message: l.noRecurringBody,
                ),
              )
            else if (rules != null)
              SliverPadding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.page,
                ),
                sliver: SliverToBoxAdapter(
                  child: SurfaceCard(
                    padding: EdgeInsets.zero,
                    children: [for (final r in rules) _RuleTile(r)],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

String frequencyLabel(BuildContext context, RecurrenceFrequency f) {
  final l = context.l10n;
  return switch (f) {
    RecurrenceFrequency.daily => l.repeatDaily,
    RecurrenceFrequency.weekly => l.repeatWeekly,
    RecurrenceFrequency.monthly => l.repeatMonthly,
    RecurrenceFrequency.yearly => l.repeatYearly,
  };
}

/// What a repeating payment is called: its note, else its category.
String recurringTitle(BuildContext context, RecurringRuleView view) {
  final note = view.rule.template.note;
  return note.isNotEmpty
      ? note
      : (view.categoryName ?? context.l10n.recurringEntry);
}

/// A repeating payment's category badge, or the transfer arrows.
class RecurringBadge extends StatelessWidget {
  const RecurringBadge(this.view, {super.key, this.size = 40});

  final RecurringRuleView view;
  final double size;

  @override
  Widget build(BuildContext context) {
    final t = view.rule.template;
    if (t.type == TransactionType.transfer) {
      return TintedBadge(icon: AppIcons.transfer, size: size);
    }
    return CategoryBadge(
      view.categoryName == null
          ? null
          : Category(
              id: t.categoryId!,
              name: view.categoryName!,
              kind: CategoryKind.expense,
              iconKey: view.categoryIcon,
              color: view.categoryColor,
            ),
      size: size,
    );
  }
}

class _RuleTile extends StatelessWidget {
  const _RuleTile(this.view);

  final RecurringRuleView view;

  Future<void> _stop(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final l = context.l10n;
    final repo = getIt<RecurringRepository>();
    await repo.delete(view.rule.id);
    await getIt<ReminderScheduler>().sync(await repo.active());
    messenger.toast(l.stoppedRepeating);
  }

  Future<void> _toggleRemind(bool on) async {
    final repo = getIt<RecurringRepository>();
    final reminders = getIt<ReminderScheduler>();
    if (on) await reminders.requestPermission();
    await repo.setRemind(view.rule.id, on);
    await reminders.sync(await repo.active());
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final rule = view.rule;
    final t = rule.template;
    final title = recurringTitle(context, view);
    final next = rule.nextRunAt;
    return Padding(
      key: Key('rule-$title'),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.l,
        AppSpacing.m,
        AppSpacing.xs,
        AppSpacing.m,
      ),
      child: Row(
        children: [
          RecurringBadge(view),
          const SizedBox(width: kBadgeGap),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: context.text.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '${frequencyLabel(context, rule.frequency)} · '
                  '${view.accountName}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySmall,
                ),
                if (next != null)
                  Text(
                    l.nextOn(context.dayLabel(next)),
                    style: context.text.bodySmall,
                  ),
              ],
            ),
          ),
          // Fits, so the menu after it stays on screen.
          FitEnd(
            fraction: 0.3,
            child: AmountText(t.amount, style: context.text.titleSmall),
          ),
          PopupMenuButton<void>(
            icon: Icon(
              AppIcons.overflow,
              size: 18,
              color: context.colors.inkMuted,
            ),
            itemBuilder: (_) => [
              CheckedPopupMenuItem(
                checked: rule.remind,
                onTap: () => _toggleRemind(!rule.remind),
                child: Text(l.remindMe),
              ),
              PopupMenuItem(
                onTap: () => _stop(context),
                child: Text(l.stopRepeating),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
