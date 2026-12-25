import 'package:flutter/material.dart';

import '../../../core/money/money_format.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/context_x.dart';
import '../../../core/widgets/amount_text.dart';
import '../../../core/widgets/fit_end.dart';
import '../domain/budget.dart';

extension BudgetStatusColor on BudgetStatus {
  Color color(AppColors c) => switch (this) {
    BudgetStatus.onTrack => c.brand,
    BudgetStatus.nearLimit => c.warning,
    BudgetStatus.over => c.danger,
  };
}

/// A rounded progress bar for a budget line: green under 80 %, amber to
/// 100 %, red beyond (the overflow shows as a full red bar).
class BudgetBar extends StatelessWidget {
  const BudgetBar(this.line, {super.key, this.height = 8});

  final BudgetLine line;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final fraction = (line.permille / 1000).clamp(0.0, 1.0);
    final color = line.status.color(c);
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: SizedBox(
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: c.surfaceMuted),
            FractionallySizedBox(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: fraction,
              child: TweenAnimationBuilder<Color?>(
                tween: ColorTween(end: color),
                duration: AppMotion.slow,
                builder: (_, value, _) => ColoredBox(color: value ?? color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One budget, laid out to fit any width:
///   Name ··················· Rs 4,000
///   [██████████░░░░░░░░░░░░░░░░]
///   Rs 6,000 left ······ of Rs 10,000
class BudgetLineView extends StatelessWidget {
  const BudgetLineView({
    super.key,
    required this.name,
    required this.line,
    this.barHeight = 8,
    this.masked = false,
  });

  final String name;
  final BudgetLine line;
  final double barHeight;

  /// Hide-balances mode: amounts become dots; the bar still shows how much
  /// of the budget is used.
  final bool masked;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.titleSmall,
              ),
            ),
            const SizedBox(width: AppSpacing.s),
            FitEnd(
              child: AmountText(
                line.spent,
                masked: masked,
                style: context.text.titleSmall,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s),
        BudgetBar(line, height: barHeight),
        const SizedBox(height: AppSpacing.xs),
        BudgetLeftRow(line, masked: masked),
      ],
    );
  }
}

/// Under a [BudgetBar]: "Rs 6,000 left ······ / Rs 10,000", or "… over"
/// in the status colour.
class BudgetLeftRow extends StatelessWidget {
  const BudgetLeftRow(this.line, {super.key, this.masked = false});

  final BudgetLine line;
  final bool masked;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            budgetLeftLabel(context, line, masked: masked),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.bodySmall!.copyWith(
              color: line.status.color(context.colors),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        FitEnd(
          fraction: 0.4,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('/ ', style: context.text.bodySmall),
              AmountText(
                line.limit,
                masked: masked,
                style: context.text.bodySmall,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// "Rs 6,000 left" / "Rs 1,200 over", dots when balances are hidden.
String budgetLeftLabel(
  BuildContext context,
  BudgetLine line, {
  bool masked = false,
}) {
  final l = context.l10n;
  final left = masked
      ? '${line.left.currency.symbol} ${AmountText.maskedDigits}'
      : const MoneyFormat().format(line.left.abs());
  return line.left.isNegative ? l.budgetOver(left) : l.budgetLeft(left);
}
