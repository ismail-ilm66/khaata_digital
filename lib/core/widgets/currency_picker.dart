import 'package:flutter/widgets.dart';

import '../money/currency.dart';
import '../theme/context_x.dart';
import 'app_sheet.dart';

/// Every currency, the common ones first, searchable by code or name
/// ("UGX", "shilling") (#221). Settings, onboarding and the account form
/// all pick with this.
Future<Currency?> pickCurrency(
  BuildContext context, {
  required String title,
  required Currency selected,
}) {
  final l = context.l10n;
  final rest = Currency.all.skip(Currency.known.length).toList()
    ..sort((a, b) => a.code.compareTo(b.code));
  PickItem<Currency> item(Currency c, String group) => PickItem(
    value: c,
    title: c.code,
    subtitle: c.symbol == c.code ? c.name : '${c.name} · ${c.symbol}',
    group: group,
  );
  return pickOne<Currency>(
    context,
    title: title,
    selected: selected,
    items: [
      for (final c in Currency.known) item(c, l.currencyCommon),
      for (final c in rest) item(c, l.currencyAll),
    ],
  );
}
