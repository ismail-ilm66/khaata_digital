import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/dates/calendar_day.dart';
import '../../../core/l10n/date_labels.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/context_x.dart';
import '../../../core/widgets/amount_text.dart';
import '../../../core/widgets/section.dart';
import '../../../core/widgets/surface_card.dart';
import '../../budgets/presentation/budget_bar.dart';
import '../../recurring/presentation/recurring_screen.dart';
import '../../reports/presentation/report_charts.dart';
import '../../settings/presentation/cubit/preference_cubits.dart';
import '../../to_pay/presentation/to_pay_widgets.dart';
import '../../transactions/domain/entry_query.dart';
import '../../transactions/presentation/entries_screen.dart';
import '../../warranties/domain/warranty.dart';
import '../../warranties/presentation/warranty_widgets.dart';
import '../domain/home_layout.dart';
import 'home_cubit.dart';
import 'needs_attention.dart';

/// The sections that can be added to Home (#204). Each opens its own
/// screen from its title, shows a few rows, and says so quietly when
/// there's nothing to show: the user put it there.

extension HomeSectionText on HomeSection {
  String title(AppLocalizations l) => switch (this) {
    HomeSection.summary => l.homeSectionSummary,
    HomeSection.quickActions => l.homeSectionQuickActions,
    HomeSection.accounts => l.accounts,
    HomeSection.attention => l.needsAttention,
    HomeSection.recent => l.recent,
    HomeSection.spending => l.spendingByCategory,
    HomeSection.people => l.people,
    HomeSection.warranties => l.warrantiesEndingSoon,
    HomeSection.toPay => l.toPay,
    HomeSection.recurring => l.recurring,
    HomeSection.budgets => l.budgets,
  };

  /// One line under its name in "Add to Home".
  String about(AppLocalizations l) => switch (this) {
    HomeSection.summary => l.homeAboutSummary,
    HomeSection.quickActions => l.homeAboutQuickActions,
    HomeSection.accounts => l.homeAboutAccounts,
    HomeSection.attention => l.homeAboutAttention,
    HomeSection.recent => l.homeAboutRecent,
    HomeSection.spending => l.homeAboutSpending,
    HomeSection.people => l.homeAboutPeople,
    HomeSection.warranties => l.homeAboutWarranties(warrantyEndingSoonDays),
    HomeSection.toPay => l.homeAboutToPay,
    HomeSection.recurring => l.homeAboutRecurring,
    HomeSection.budgets => l.homeAboutBudgets,
  };
}

/// A section with nothing in it right now.
class HomeSectionEmpty extends StatelessWidget {
  const HomeSectionEmpty({super.key});

  @override
  Widget build(BuildContext context) => SurfaceCard(
    padding: const EdgeInsets.all(AppSpacing.l),
    children: [
      Text(
        context.l10n.homeSectionEmpty,
        style: context.text.bodyMedium!.copyWith(
          color: context.colors.inkMuted,
        ),
      ),
    ],
  );
}

/// At most this many rows in a list section; its screen has the rest.
const int _rows = 3;

/// The shown month's spending by category, largest first; a category
/// opens its entries for the month.
class HomeSpending extends StatelessWidget {
  const HomeSpending({super.key, required this.state, required this.masked});

  final HomeState state;
  final bool masked;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final report = state.report;
    final cycle = context.watch<BudgetCycleCubit>().state;
    final locale = Localizations.localeOf(context).toLanguageTag();
    return Section(
      key: const Key('homeSpending'),
      title: l.spendingByCategory,
      onTap: () => context.go(Routes.reports),
      child: report == null || report.spending.isEmpty
          ? const HomeSectionEmpty()
          : SurfaceCard(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.l,
                vertical: AppSpacing.s,
              ),
              children: [
                CategoryBars(
                  slices: report.spending,
                  total: report.expense,
                  masked: masked,
                  noCategoryLabel: l.noCategory,
                  onCategoryTap: (category) {
                    if (category == null) return;
                    context.push(
                      Routes.entries,
                      extra: EntriesArgs(
                        title: category.name,
                        subtitle: cycle.label(state.cycle!, locale: locale),
                        query: EntryQuery(
                          categoryIds: {category.id},
                          range: cycle.rangeOf(state.cycle!),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
    );
  }
}

/// Udhaar both ways, as on Needs attention.
class HomePeople extends StatelessWidget {
  const HomePeople({super.key, required this.state, required this.masked});

  final HomeState state;
  final bool masked;

  @override
  Widget build(BuildContext context) {
    final rows = NeedsAttention(
      state: state,
      masked: masked,
    ).people(context, context.watch<CurrencyCubit>().state).toList();
    return Section(
      key: const Key('homePeople'),
      title: context.l10n.people,
      onTap: () => context.push(Routes.people),
      child: rows.isEmpty
          ? const HomeSectionEmpty()
          : SurfaceCard(children: rows),
    );
  }
}

/// Warranties ending within [warrantyEndingSoonDays], soonest first.
class HomeWarranties extends StatelessWidget {
  const HomeWarranties({super.key, required this.state});

  final HomeState state;

  @override
  Widget build(BuildContext context) {
    final today = CalendarDay.of(DateTime.now());
    final soon =
        (state.warranties ?? const <Warranty>[])
            .where((w) => w.statusOn(today) == WarrantyStatus.endingSoon)
            .toList()
          ..sort((a, b) => a.daysLeft(today).compareTo(b.daysLeft(today)));
    return Section(
      key: const Key('homeWarranties'),
      title: context.l10n.warrantiesEndingSoon,
      onTap: () => context.push(Routes.warranties),
      child: soon.isEmpty
          ? const HomeSectionEmpty()
          : SurfaceCard(
              padding: EdgeInsets.zero,
              children: [
                for (final w in soon.take(_rows))
                  WarrantyTile(
                    warranty: w,
                    today: today,
                    onTap: () => context.push(Routes.warranty(w.id)),
                  ),
              ],
            ),
    );
  }
}

/// What's still to pay, soonest first, each with its Pay button.
class HomeToPay extends StatelessWidget {
  const HomeToPay({super.key, required this.state});

  final HomeState state;

  @override
  Widget build(BuildContext context) {
    final open = state.toPay!;
    return Section(
      key: const Key('homeToPaySection'),
      title: context.l10n.toPay,
      onTap: () => context.push(Routes.toPay),
      child: open.isEmpty
          ? const HomeSectionEmpty()
          : ExpenseCategories(
              builder: (context, categories) => SurfaceCard(
                padding: EdgeInsets.zero,
                children: [
                  for (final item in open.take(_rows))
                    ToPayRow(
                      item: item,
                      category: categories[item.categoryId],
                      onTap: () => context.push(Routes.toPay),
                    ),
                ],
              ),
            ),
    );
  }
}

/// The next repeating payments, soonest first.
class HomeRecurring extends StatelessWidget {
  const HomeRecurring({super.key, required this.state, required this.masked});

  final HomeState state;
  final bool masked;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final next =
        (state.recurring ?? const [])
            .where((v) => v.rule.nextRunAt != null)
            .toList()
          ..sort((a, b) => a.rule.nextRunAt!.compareTo(b.rule.nextRunAt!));
    return Section(
      key: const Key('homeRecurring'),
      title: l.recurring,
      onTap: () => context.push(Routes.recurring),
      child: next.isEmpty
          ? const HomeSectionEmpty()
          : SurfaceCard(
              children: [
                for (final v in next.take(_rows))
                  SettingTile(
                    leading: RecurringBadge(v, size: 32),
                    title: recurringTitle(context, v),
                    subtitle: l.nextOn(context.dayLabel(v.rule.nextRunAt!)),
                    trailing: AmountText(
                      v.rule.template.amount,
                      masked: masked,
                      style: context.text.titleSmall,
                    ),
                    onTap: () => context.push(Routes.recurring),
                  ),
              ],
            ),
    );
  }
}

/// Every category budget for the shown month, fullest first.
class HomeBudgets extends StatelessWidget {
  const HomeBudgets({super.key, required this.state, required this.masked});

  final HomeState state;
  final bool masked;

  @override
  Widget build(BuildContext context) {
    final lines = state.budgets!.lines;
    return Section(
      key: const Key('homeBudgetsSection'),
      title: context.l10n.budgets,
      onTap: () => context.push(Routes.budgets),
      child: lines.isEmpty
          ? const HomeSectionEmpty()
          : SurfaceCard(
              padding: const EdgeInsets.all(AppSpacing.l),
              children: [
                for (final (i, line) in lines.indexed) ...[
                  if (i > 0) const SizedBox(height: AppSpacing.l),
                  BudgetLineView(
                    name: line.category!.name,
                    line: line,
                    masked: masked,
                  ),
                ],
              ],
            ),
    );
  }
}
