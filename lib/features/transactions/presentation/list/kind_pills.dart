import 'package:flutter/material.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/context_x.dart';
import '../../../../core/widgets/pill_button.dart';
import '../../domain/entry_query.dart';
import '../../domain/transaction_type.dart';
import '../../../../core/telemetry/telemetry.dart';
import '../../../../core/di/injection.dart';

/// The kinds of entry a list can show: All / Expenses / Income / Udhaar /
/// Transfers. Expenses and Income leave udhaar out, so they add up to the
/// totals shown with them.
enum EntryKind {
  all,
  expenses,
  income,
  udhaar,
  transfers;

  static EntryKind of(EntryQuery q) => q.onlyUdhaar
      ? udhaar
      : q.types.contains(TransactionType.expense)
      ? expenses
      : q.types.contains(TransactionType.income)
      ? income
      : q.types.contains(TransactionType.transfer)
      ? transfers
      : all;

  EntryQuery applyTo(EntryQuery q) => q.copyWith(
    types: switch (this) {
      expenses => {TransactionType.expense},
      income => {TransactionType.income},
      transfers => {TransactionType.transfer},
      all || udhaar => {},
    },
    excludeUdhaar: this == expenses || this == income,
    onlyUdhaar: this == udhaar,
  );
}

/// One pill per [EntryKind], spaced for a horizontal row (Transactions,
/// an account's statement).
List<Widget> kindPills(
  BuildContext context,
  EntryQuery q,
  ValueChanged<EntryQuery> onChanged,
) {
  final l = context.l10n;
  final kind = EntryKind.of(q);
  return [
    for (final (k, label) in [
      (EntryKind.all, l.kindAll),
      (EntryKind.expenses, l.kindExpenses),
      (EntryKind.income, l.typeIncome),
      (EntryKind.udhaar, l.typeUdhaar),
      (EntryKind.transfers, l.kindTransfers),
    ]) ...[
      if (k != EntryKind.all) const SizedBox(width: AppSpacing.s),
      PillButton(
        key: Key('kind-${k.name}'),
        label: label,
        selected: kind == k,
        onTap: () {
          getIt<Telemetry>().event('filter_used', {'kind': k.name});
          onChanged(k.applyTo(q));
        },
      ),
    ],
  ];
}
