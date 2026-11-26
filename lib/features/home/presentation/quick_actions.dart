import 'package:flutter/material.dart';

import '../../../core/telemetry/telemetry.dart';
import '../../../core/di/injection.dart';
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

/// Home's row of shortcuts under the main card: the editor opened straight
/// on Expense, Income, Transfer, a loan ("I gave"), or a transfer into
/// savings. The bar's + still opens a plain expense.
class QuickActions extends StatelessWidget {
  const QuickActions({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = ChartPalette.of(context);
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
            _Action(
              name: 'expense',
              icon: AppIcons.arrowUpRight,
              color: p[7],
              label: l.typeExpense,
              onTap: () => EntryEditor.start(context),
            ),
            _Action(
              name: 'income',
              icon: AppIcons.arrowDownLeft,
              color: context.colors.income,
              label: l.typeIncome,
              onTap: () =>
                  EntryEditor.start(context, type: TransactionType.income),
            ),
            _Action(
              name: 'transfer',
              icon: AppIcons.transfer,
              color: p[0],
              label: l.typeTransfer,
              onTap: () =>
                  EntryEditor.start(context, type: TransactionType.transfer),
            ),
            _Action(
              name: 'loan',
              icon: AppIcons.loan,
              color: p[6],
              label: l.actionLoan,
              onTap: () =>
                  EntryEditor.start(context, udhaar: UdhaarDirection.gave),
            ),
            _Action(
              name: 'invest',
              icon: AppIcons.invest,
              color: p[3],
              label: l.actionInvest,
              onTap: () => EntryEditor.start(
                context,
                type: TransactionType.transfer,
                toAccountType: AccountType.savings,
              ),
            ),
          ],
        ),
      ],
    );
  }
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
