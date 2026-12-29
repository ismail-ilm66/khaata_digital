import 'package:flutter/material.dart';

import '../feedback/haptics.dart';
import '../money/amount_buffer.dart';
import '../money/calculation.dart';
import '../money/currency.dart';
import '../money/money_format.dart';
import '../theme/app_tokens.dart';
import '../theme/app_typography.dart';
import '../theme/context_x.dart';
import 'app_icons.dart';
import 'app_sheet.dart';
import 'hero_amount_field.dart';

/// Opens the calculator, starting from [amount] (plain text, "2520.5").
/// Returns the answer the same way, or null when closed without Use
/// (#219).
Future<String?> showCalculator(
  BuildContext context, {
  required Currency currency,
  String amount = '',
}) => showAppSheet<String>(
  context,
  name: 'calculator',
  builder: (_) => _CalculatorSheet(currency: currency, amount: amount),
);

class _CalculatorSheet extends StatefulWidget {
  const _CalculatorSheet({required this.currency, required this.amount});

  final Currency currency;
  final String amount;

  @override
  State<_CalculatorSheet> createState() => _CalculatorSheetState();
}

class _CalculatorSheetState extends State<_CalculatorSheet> {
  late var _calc = Calculation.from(widget.amount);

  void _press(CalcKey key) {
    Haptics.selection();
    setState(() => _calc = _calc.press(key, widget.currency));
  }

  /// "1,200 + 350".
  String get _sum => _calc.tokens
      .map(
        (t) => t.length == 1 && !RegExp(r'\d').hasMatch(t)
            ? t
            : GroupedAmountFormatter.group(t),
      )
      .join(' ');

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final answer = _calc.result(widget.currency);
    final shown = answer == null ? null : const MoneyFormat().format(answer);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.l,
        0,
        AppSpacing.l,
        AppSpacing.l,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The sum, and its answer as it'll be saved.
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // A space when empty keeps the line's height at any text
                // size.
                Text(
                  _calc.isSum ? _sum : ' ',
                  key: const Key('calcSum'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textDirection: TextDirection.ltr,
                  style: context.text.titleMedium!.copyWith(
                    color: c.inkMuted,
                    fontFeatures: AppTypography.tabular,
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    shown ??
                        (_calc.tokens.isEmpty
                            ? '${widget.currency.symbol} 0'
                            : '—'),
                    key: const Key('calcAnswer'),
                    textDirection: TextDirection.ltr,
                    style: context.text.displaySmall!.copyWith(
                      fontWeight: FontWeight.w800,
                      fontFeatures: AppTypography.tabular,
                      color: answer == null ? c.inkMuted : c.ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.m),
          _Keys(onKey: _press, decimals: widget.currency.decimals > 0),
          const SizedBox(height: AppSpacing.m),
          FilledButton(
            key: const Key('calcUse'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadii.m),
              ),
            ),
            onPressed: answer == null
                ? null
                : () => Navigator.of(
                    context,
                  ).pop(AmountBuffer.fromMoney(answer).text),
            child: Text(shown == null ? l.calculator : l.calculatorUse(shown)),
          ),
        ],
      ),
    );
  }
}

/// C ⌫ % ÷ / 7 8 9 × / 4 5 6 − / 1 2 3 + / 00 0 . =
class _Keys extends StatelessWidget {
  const _Keys({required this.onKey, required this.decimals});

  final ValueChanged<CalcKey> onKey;
  final bool decimals;

  static const _rows = [
    [CalcKey.clear, CalcKey.backspace, CalcKey.percent, CalcKey.divide],
    [CalcKey.d7, CalcKey.d8, CalcKey.d9, CalcKey.times],
    [CalcKey.d4, CalcKey.d5, CalcKey.d6, CalcKey.minus],
    [CalcKey.d1, CalcKey.d2, CalcKey.d3, CalcKey.plus],
    [CalcKey.doubleZero, CalcKey.d0, CalcKey.decimal, CalcKey.equals],
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final row in _rows)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.s),
            child: Row(
              children: [
                for (final (i, k) in row.indexed) ...[
                  if (i > 0) const SizedBox(width: AppSpacing.s),
                  Expanded(
                    child: _Key(
                      k,
                      onKey: onKey,
                      enabled: k != CalcKey.decimal || decimals,
                    ),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _Key extends StatelessWidget {
  const _Key(this.k, {required this.onKey, required this.enabled});

  final CalcKey k;
  final ValueChanged<CalcKey> onKey;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final op = k.isOperator || k == CalcKey.percent || k == CalcKey.equals;
    final fn = k == CalcKey.clear || k == CalcKey.backspace;
    // Operators as icons: the font's × ÷ − are too small to read.
    final (String? label, IconData? icon, String? spoken) = switch (k) {
      CalcKey.clear => ('C', null, null),
      CalcKey.percent => (null, AppIcons.calcPercent, '%'),
      CalcKey.divide => (null, AppIcons.calcDivide, '÷'),
      CalcKey.times => (null, AppIcons.calcTimes, '×'),
      CalcKey.minus => (null, AppIcons.calcMinus, '−'),
      CalcKey.plus => (null, AppIcons.calcPlus, '+'),
      CalcKey.equals => (null, AppIcons.calcEquals, '='),
      CalcKey.doubleZero => ('00', null, null),
      CalcKey.decimal => ('.', null, null),
      CalcKey.backspace => (null, AppIcons.backspace, context.l10n.delete),
      _ => ('${k.index}', null, null),
    };
    final color = op ? c.brand : (fn ? c.inkMuted : c.ink);
    return Material(
      color: op ? c.brand.withValues(alpha: 0.12) : c.surfaceMuted,
      borderRadius: BorderRadius.circular(AppRadii.m),
      child: InkWell(
        key: ValueKey('calc-${k.name}'),
        borderRadius: BorderRadius.circular(AppRadii.m),
        onTap: enabled ? () => onKey(k) : null,
        onLongPress: k == CalcKey.backspace ? () => onKey(CalcKey.clear) : null,
        child: SizedBox(
          height: 52,
          child: Center(
            child: label == null
                ? Icon(icon, size: 22, color: color, semanticLabel: spoken)
                : Text(
                    label,
                    style: context.text.titleLarge!.copyWith(
                      fontWeight: FontWeight.w700,
                      fontFeatures: AppTypography.tabular,
                      color: enabled ? color : color.withValues(alpha: 0.3),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
