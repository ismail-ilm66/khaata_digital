import 'package:flutter/material.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/money/currency.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/context_x.dart';
import '../../../../core/widgets/amount_text.dart';
import '../../../../core/widgets/app_icons.dart';
import '../../../../core/widgets/watch.dart';
import '../../../accounts/domain/account.dart';
import '../../../categories/domain/category.dart';
import '../../domain/entry_query.dart';
import '../../domain/transactions_repository.dart';

/// Above a filtered list: what's filtered, how many entries, and what they
/// add up to (#214). The period card above keeps the whole month, so the
/// tag or category's share is easy to see against it. Every match counts,
/// not just the page loaded; udhaar is counted but not added, as on the
/// card.
class FilteredTotal extends StatelessWidget {
  const FilteredTotal({
    super.key,
    required this.query,
    required this.currency,
    this.masked = false,
  });

  final EntryQuery query;
  final Currency currency;
  final bool masked;

  /// The filters by name: tags as they are, categories and accounts
  /// looked up.
  static Stream<List<String>> _names(EntryQuery q) async* {
    final names = <String>[...q.tags];
    if (q.categoryIds.isNotEmpty) {
      final all = await getIt<CategoriesRepository>().all();
      names.addAll(
        all.where((c) => q.categoryIds.contains(c.id)).map((c) => c.name),
      );
    }
    if (q.accountIds.isNotEmpty) {
      final overview = await getIt<AccountsRepository>().watchOverview().first;
      names.addAll(
        overview.accounts
            .where((s) => q.accountIds.contains(s.account.id))
            .map((s) => s.account.name),
      );
    }
    yield names;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.s,
        AppSpacing.page,
        0,
      ),
      child: DecoratedBox(
        key: const Key('filteredTotal'),
        decoration: BoxDecoration(
          color: c.brand.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(AppRadii.m),
          border: Border.all(color: c.brand.withValues(alpha: 0.18)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.l,
            vertical: AppSpacing.m,
          ),
          child: Watch<EntrySummary>(
            () => getIt<TransactionsRepository>().watchSummary(query),
            sourceKey: query.copyWith(limit: 0),
            builder: (context, summary) {
              final s = summary ?? EntrySummary.empty;
              final spent = s.totals.expenseIn(currency);
              final income = s.totals.incomeIn(currency);
              return Row(
                children: [
                  // The names give way first, and only when there's no
                  // room left for them.
                  Expanded(
                    child: Row(
                      children: [
                        Flexible(
                          child: Watch<List<String>>(
                            () => _names(query),
                            sourceKey: [
                              ...query.tags,
                              ...query.categoryIds,
                              ...query.accountIds,
                            ].join('|'),
                            builder: (context, names) =>
                                names == null || names.isEmpty
                                ? const SizedBox.shrink()
                                : _NameChip(names.join(', ')),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s),
                        Text(
                          l.reportEntries(s.count),
                          key: const Key('filteredCount'),
                          style: context.text.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s),
                  if (!spent.isZero)
                    AmountText(
                      -spent,
                      key: const Key('filteredSpent'),
                      masked: masked,
                      style: context.text.titleSmall,
                    ),
                  if (!spent.isZero && !income.isZero)
                    const SizedBox(width: AppSpacing.m),
                  if (!income.isZero)
                    AmountText(
                      income,
                      key: const Key('filteredIncome'),
                      signed: true,
                      colored: true,
                      masked: masked,
                      style: context.text.titleSmall,
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _NameChip extends StatelessWidget {
  const _NameChip(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s + 2,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: c.brand.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadii.s),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(AppIcons.filter, size: 14, color: c.brand),
          const SizedBox(width: AppSpacing.xs),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.labelMedium?.copyWith(
                color: c.brand,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
