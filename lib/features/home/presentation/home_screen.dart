import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/app_refresh.dart';
import '../../../core/di/injection.dart';
import '../../../core/feedback/haptics.dart';
import '../../../core/money/money.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/update/update_offer.dart';
import '../../../core/theme/context_x.dart';
import '../../../core/widgets/amount_text.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/hero_card.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/tinted_badge.dart';
import '../../../core/money/money_format.dart';
import '../../../core/dates/budget_cycle.dart';
import '../../budgets/domain/budget.dart';
import '../../../core/widgets/page_scaffold.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/section.dart';
import '../../../core/widgets/surface_card.dart';
import '../../accounts/domain/account.dart';
import '../../accounts/presentation/account_badge.dart';
import '../../accounts/presentation/accounts_screen.dart';
import '../../accounts/presentation/ordered_accounts.dart';
import '../../budgets/presentation/budget_bar.dart';
import '../../onboarding/presentation/home_tour.dart';
import '../../security/presentation/reveal_balances.dart';
import '../../settings/presentation/cubit/preference_cubits.dart';
import '../../transactions/domain/entry_query.dart';
import '../../transactions/domain/transaction_type.dart';
import '../../transactions/presentation/entries_screen.dart';
import '../../transactions/presentation/form/entry_editor_screen.dart';
import '../../transactions/presentation/widgets/entry_tile.dart';
import '../../settings/domain/setting_key.dart';
import '../../settings/domain/settings_repository.dart';
import 'home_cubit.dart';
import 'needs_attention.dart';
import 'quick_actions.dart';

/// Home (spec 3.2 #2): the month's spending, accounts, what needs
/// attention, recent entries.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<HomeCubit>()..start(),
      // The how-to tour, the first time Home has something to show.
      child: BlocListener<HomeCubit, HomeState>(
        listenWhen: (a, b) => a.loading && !b.loading,
        // Then, on later visits, a newer version on Google Play.
        listener: (context, _) =>
            WidgetsBinding.instance.addPostFrameCallback((_) async {
              // One or the other per launch: never an offer right after
              // the first-run tour.
              final toured =
                  await getIt<SettingsRepository>().read(SettingKey.tourDone) ==
                  'true';
              if (!context.mounted) return;
              toured
                  ? await maybeOfferUpdate(context)
                  : await maybeStartHomeTour(context);
            }),
        child: const _HomeView(),
      ),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  /// This month and the eleven before it.
  Future<void> _chooseMonth(BuildContext context, HomeState s) async {
    final cubit = context.read<HomeCubit>();
    final cycle = context.read<BudgetCycleCubit>().state;
    final locale = Localizations.localeOf(context).toLanguageTag();
    var id = s.current!;
    final months = [for (var i = 0; i < 12; i++, id = id.previous) id];
    final picked = await pickOne<CycleId>(
      context,
      title: context.l10n.chooseMonth,
      searchable: false,
      selected: s.cycle,
      items: [
        for (final m in months)
          PickItem(
            value: m,
            title: cycle.label(m, locale: locale, long: true),
          ),
      ],
    );
    if (picked != null) cubit.show(picked);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final s = context.watch<HomeCubit>().state;
    final masked = context.watch<HideBalanceCubit>().state.masked;
    final cycle = context.watch<BudgetCycleCubit>().state;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final hour = DateTime.now().hour;

    return PageScaffold(
      subtitle: hour < 12
          ? l.greetingMorning
          : hour < 17
          ? l.greetingAfternoon
          : l.greetingEvening,
      // The month shown (it follows the month-start setting); tap to pick
      // an earlier one.
      title: s.cycle == null
          ? ''
          : cycle.label(s.cycle!, locale: locale, long: true),
      onTitleTap: s.cycle == null ? null : () => _chooseMonth(context, s),
      onRefresh: () async {
        Haptics.selection();
        await getIt<AppRefresh>().recurring();
      },
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          KeyedSubtree(key: TourTargets.eye, child: const BalanceEyeButton()),
          const SizedBox(width: AppSpacing.s),
          HeaderButton(
            key: const Key('homeSearch'),
            icon: AppIcons.search,
            tooltip: l.search,
            onPressed: () => context.push(Routes.search),
          ),
        ],
      ),
      slivers: [
        if (!s.loading)
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
            sliver: SliverList.list(
              children: [
                _SummaryCard(state: s, masked: masked),
                const SizedBox(height: AppSpacing.l),
                const QuickActions(),
                const SizedBox(height: AppSpacing.xl),
                Section(
                  key: TourTargets.accounts,
                  title: l.accounts,
                  onTap: () => context.push(Routes.accounts),
                  child: OrderedAccounts(
                    accounts: s.overview!.accounts,
                    builder: (context, accounts) =>
                        _AccountsCarousel(accounts: accounts, masked: masked),
                  ),
                ),
                NeedsAttention(state: s, masked: masked),
                Section(
                  title: l.recent,
                  trailing: s.recent!.isEmpty
                      ? null
                      : TextButton(
                          key: const Key('homeSeeAll'),
                          onPressed: () => context.go(Routes.transactions),
                          child: Text(l.seeAll),
                        ),
                  child: s.recent!.isEmpty
                      ? SurfaceCard(
                          children: [
                            EmptyState(
                              icon: AppIcons.quickAdd.filled,
                              title: l.noTransactions,
                              message: l.noTransactionsBody,
                              action: FilledButton(
                                onPressed: () => EntryEditor.open(context),
                                child: Text(l.addTransaction),
                              ),
                            ),
                          ],
                        )
                      : SurfaceCard(
                          padding: EdgeInsets.zero,
                          children: [
                            for (final v in s.recent!)
                              EntryTile(
                                v,
                                onTap: () =>
                                    context.push(Routes.entry(v.entry.id)),
                              ),
                          ],
                        ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Net worth leads; beside it, the month's money in and out; under it, the
/// overall budget's bar with what's left, or a way to set one. The month
/// is the one in the header. Every figure opens what's behind it.
class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.state, required this.masked});

  final HomeState state;
  final bool masked;

  /// The month's entries of [types], loans left out to match the totals.
  void _show(BuildContext context, String title, Set<TransactionType> types) {
    final cycle = context.read<BudgetCycleCubit>().state;
    final id = state.cycle!;
    context.push(
      Routes.entries,
      extra: EntriesArgs(
        title: title,
        subtitle: cycle.label(
          id,
          locale: Localizations.localeOf(context).toLanguageTag(),
        ),
        query: EntryQuery(
          types: types,
          range: cycle.rangeOf(id),
          excludeUdhaar: true,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final currency = context.watch<CurrencyCubit>().state;
    final income = state.totals!.incomeIn(currency);
    final spent = state.totals!.expenseIn(currency);
    final budgets = state.budgets!;
    final overall = budgets.overall;
    final net = state.overview!.netWorth;
    final others = [
      for (final e in net.entries)
        if (e.key != currency) e.value,
    ];

    return HeroCard(
      // Read colours and text styles under the card (white on the green).
      child: Builder(
        builder: (context) {
          final c = context.colors;
          final muted = context.text.bodySmall!.copyWith(color: c.inkMuted);
          Widget flow(
            Key key,
            String label,
            Widget amount,
            VoidCallback onTap,
          ) => _Figure(
            key: key,
            onTap: onTap,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(label, style: muted),
                const SizedBox(width: AppSpacing.xs),
                amount,
              ],
            ),
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Net worth takes what In / Out leave; they keep at most
              // half the width and shrink to fit. The tour's "your month"
              // step points here: the whole card is too tall for its
              // callout on a small phone in Urdu.
              LayoutBuilder(
                key: TourTargets.summary,
                builder: (context, box) => Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _Figure(
                        key: const Key('homeNetWorth'),
                        onTap: () => context.push(Routes.accounts),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l.netWorth, style: muted),
                            const SizedBox(height: AppSpacing.xs),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: AlignmentDirectional.centerStart,
                              child: AmountText(
                                net[currency] ?? Money.zero(currency),
                                key: const Key('netWorth'),
                                masked: masked,
                                animated: true,
                                style: context.text.headlineLarge,
                              ),
                            ),
                            for (final m in others)
                              AmountText(
                                m,
                                masked: masked,
                                style: context.text.bodySmall,
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.m),
                    // Loans are left out, as everywhere money in or out is
                    // counted.
                    ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: box.maxWidth / 2),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.topEnd,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const SizedBox(height: AppSpacing.s),
                            flow(
                              const Key('statIncome'),
                              l.moneyIn,
                              AmountText(
                                income,
                                signed: true,
                                masked: masked,
                                style: context.text.titleSmall,
                              ),
                              () => _show(context, l.income, {
                                TransactionType.income,
                              }),
                            ),
                            flow(
                              const Key('statSpent'),
                              l.moneyOut,
                              AmountText(
                                -spent,
                                key: const Key('spent'),
                                signed: true,
                                masked: masked,
                                animated: true,
                                style: context.text.titleSmall,
                              ),
                              () => _show(context, l.spent, {
                                TransactionType.expense,
                              }),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.m),
              if (overall != null)
                _Figure(
                  key: const Key('homeBudgets'),
                  onTap: () => context.push(Routes.budgets),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      BudgetBar(overall, height: 6),
                      const SizedBox(height: AppSpacing.s),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // A long amount shrinks rather than cutting off.
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: AlignmentDirectional.centerStart,
                              child: Text(
                                _leftLabel(context, overall),
                                maxLines: 1,
                                style: context.text.bodySmall!.copyWith(
                                  color: overall.status == BudgetStatus.onTrack
                                      ? c.ink
                                      : overall.status.color(c),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.s),
                          Text(l.budgetOf(_money(overall.limit)), style: muted),
                        ],
                      ),
                    ],
                  ),
                )
              else
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        budgets.isEmpty ? l.noBudgetYet : l.noOverallBudget,
                        style: muted,
                      ),
                    ),
                    _Figure(
                      key: const Key('homeSetBudget'),
                      onTap: () => context.push(Routes.budgets),
                      child: Text(
                        budgets.isEmpty ? l.setBudget : l.budgets,
                        style: context.text.labelLarge!.copyWith(color: c.ink),
                      ),
                    ),
                  ],
                ),
            ],
          );
        },
      ),
    );
  }

  String _money(Money m) => masked ? '••••' : const MoneyFormat().format(m);

  /// "Rs 36,120 left this month" (or "… over"); a past month says which.
  String _leftLabel(BuildContext context, BudgetLine line) {
    final l = context.l10n;
    final rest = line.limit - line.spent;
    final amount = _money(rest.abs());
    if (rest.isNegative) {
      return state.isCurrent ? l.overThisMonth(amount) : l.budgetOver(amount);
    }
    return state.isCurrent ? l.leftThisMonth(amount) : l.budgetLeft(amount);
  }
}

/// A figure on the summary card that opens what's behind it.
class _Figure extends StatelessWidget {
  const _Figure({super.key, required this.onTap, required this.child});

  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(AppRadii.s),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: child,
    ),
  );
}

/// The accounts as compact chips (badge, name, balance), most-used first,
/// with "Add account" at the end.
class _AccountsCarousel extends StatelessWidget {
  const _AccountsCarousel({required this.accounts, required this.masked});

  final List<AccountSummary> accounts;
  final bool masked;

  static const double _height = 72;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget chip({
      required Widget badge,
      required Widget label,
      required VoidCallback onTap,
      Key? key,
    }) => Pressable(
      key: key,
      child: Material(
        color: c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.l),
          side: BorderSide(color: c.line.withValues(alpha: 0.6)),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadii.l),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.m,
              AppSpacing.s,
              AppSpacing.l,
              AppSpacing.s,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                badge,
                const SizedBox(width: AppSpacing.m),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 120),
                  child: label,
                ),
              ],
            ),
          ),
        ),
      ),
    );

    return SizedBox(
      height: _height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: accounts.length + 1,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.s),
        itemBuilder: (context, i) {
          if (i == accounts.length) {
            return chip(
              key: const Key('homeAddAccount'),
              onTap: () => addAccount(context),
              badge: TintedBadge(icon: AppIcons.plus, size: 40),
              label: Text(
                context.l10n.addAccount,
                style: context.text.labelMedium,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            );
          }
          final s = accounts[i];
          return chip(
            onTap: () => context.push(Routes.accounts),
            badge: AccountBadge.of(s.account, size: 40),
            label: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.account.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySmall,
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: AmountText(
                    s.balance,
                    masked: masked,
                    style: context.text.titleSmall,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
