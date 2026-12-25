import 'package:flutter/material.dart';

import '../dates/budget_cycle.dart';
import '../theme/context_x.dart';
import 'app_sheet.dart';

/// Any month from [first] to [last], newest first, with [selected] ticked
/// (Transactions, an account's page). Null if dismissed.
Future<CycleId?> pickMonth(
  BuildContext context, {
  required BudgetCycle cycle,
  required CycleId first,
  required CycleId last,
  CycleId? selected,
}) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  final months = <CycleId>[];
  for (var id = last; id.compareTo(first) >= 0; id = id.previous) {
    months.add(id);
  }
  return pickOne<CycleId>(
    context,
    title: context.l10n.pickMonth,
    selected: selected,
    items: [
      for (final m in months)
        PickItem(
          value: m,
          title: cycle.label(m, locale: locale),
        ),
    ],
  );
}
