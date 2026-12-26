import 'package:flutter/material.dart';

import '../../../core/telemetry/telemetry.dart';
import '../../../core/di/injection.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/feedback/haptics.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/chart_palette.dart';
import '../../../core/theme/context_x.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/surface_card.dart';
import '../../../core/widgets/tinted_badge.dart';
import '../../accounts/domain/account_type.dart';
import '../../people/domain/person.dart';
import '../../transactions/domain/transaction_type.dart';
import '../../transactions/presentation/form/entry_editor_screen.dart';
import '../domain/home_layout.dart';

/// Home's row of shortcuts under the main card: the editor opened straight
/// on Expense, Income, Transfer, a loan ("I gave"), or a transfer into
/// savings; the ones chosen while arranging Home (#204). The bar's + still
/// opens a plain expense.
class QuickActions extends StatelessWidget {
  const QuickActions({super.key, this.actions = QuickAction.values});

  final List<QuickAction> actions;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      key: const Key('quickActions'),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s,
        vertical: AppSpacing.m,
      ),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final a in actions)
              _Action(
                name: a.name,
                icon: a.icon,
                color: a.color(context),
                label: a.label(context.l10n),
                onTap: () => a.open(context),
              ),
          ],
        ),
      ],
    );
  }
}

extension QuickActionLook on QuickAction {
  IconData get icon => switch (this) {
    QuickAction.expense => AppIcons.arrowUpRight,
    QuickAction.income => AppIcons.arrowDownLeft,
    QuickAction.transfer => AppIcons.transfer,
    QuickAction.loan => AppIcons.loan,
    QuickAction.invest => AppIcons.invest,
  };

  Color color(BuildContext context) {
    final p = ChartPalette.of(context);
    return switch (this) {
      QuickAction.expense => p[7],
      QuickAction.income => context.colors.income,
      QuickAction.transfer => p[0],
      QuickAction.loan => p[6],
      QuickAction.invest => p[3],
    };
  }

  String label(AppLocalizations l) => switch (this) {
    QuickAction.expense => l.typeExpense,
    QuickAction.income => l.typeIncome,
    QuickAction.transfer => l.typeTransfer,
    QuickAction.loan => l.actionLoan,
    QuickAction.invest => l.actionInvest,
  };

  Future<void> open(BuildContext context) => switch (this) {
    QuickAction.expense => EntryEditor.start(context),
    QuickAction.income => EntryEditor.start(
      context,
      type: TransactionType.income,
    ),
    QuickAction.transfer => EntryEditor.start(
      context,
      type: TransactionType.transfer,
    ),
    QuickAction.loan => EntryEditor.start(
      context,
      udhaar: UdhaarDirection.gave,
    ),
    QuickAction.invest => EntryEditor.start(
      context,
      type: TransactionType.transfer,
      toAccountType: AccountType.savings,
    ),
  };
}

/// One shortcut: a tinted square and its name, a fifth of the row.
class _Action extends StatelessWidget {
  const _Action({
    required this.name,
    required this.icon,
    required this.color,
    required this.label,
    required this.onTap,
  });

  final String name;
  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Pressable(
      child: InkWell(
        key: Key('quickAction-$name'),
        onTap: () {
          Haptics.tap();
          getIt<Telemetry>().event('quick_action', {'tile': name});
          onTap();
        },
        borderRadius: BorderRadius.circular(AppRadii.m),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          child: Column(
            children: [
              TintedBadge(icon: icon, color: color, size: 48),
              const SizedBox(height: AppSpacing.s),
              // A long name (Urdu, large text) shrinks rather than wraps.
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: context.text.labelMedium!.copyWith(
                    color: context.colors.ink,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
