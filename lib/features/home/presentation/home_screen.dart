import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/app_refresh.dart';
import '../../../core/di/injection.dart';
import '../../../core/feedback/haptics.dart';
import '../../../core/money/currency.dart';
import '../../../core/money/money.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/update/update_offer.dart';
import '../../../core/theme/context_x.dart';
import '../../../core/widgets/amount_text.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/hero_card.dart';
import '../../../core/widgets/tinted_badge.dart';
import '../../../core/money/money_format.dart';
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
import '../../reminders/data/daily_reminders.dart';
import 'home_cubit.dart';
import 'needs_attention.dart';
import 'quick_actions.dart';
import '../../../core/widgets/fit_end.dart';
import '../../../core/widgets/month_swipe.dart';
import '../../../core/telemetry/telemetry.dart';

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
              if (!toured) return maybeStartHomeTour(context);
              // The notification dialog once (DECISIONS #165); then, on
              // later launches, a newer version.
              if (await askNotificationsOnce('home')) return;
              if (context.mounted) await maybeOfferUpdate(context);
            }),
        child: const _HomeView(),
      ),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView();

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
      // This month (it follows the month-start setting), on one line.
      fitTitle: true,
      title: s.cycle == null
          ? ''
          : cycle.label(s.cycle!, locale: locale, long: true),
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
                Builder(
                  builder: (context) {
                    final h = s.history(
                      context.watch<BudgetCycleCubit>().state,
                    );
                    final home = context.read<HomeCubit>();
                    return MonthSwipe(
                      available: h.available,
                      back: h.back,
                      onStep: home.step,
                      onBackToNow: home.showCurrent,
                      where: 'home',
                      child: _SummaryCard(state: s, masked: masked),
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.l),
                const QuickActions(),
                const SizedBox(height: AppSpacing.xl),
                Section(
                  key: TourTargets.accounts,
                  title: l.accounts,
                  onTap: () => context.push(Routes.accounts),
                  trailing: const _AccountsLayoutButton(),
                  child: OrderedAccounts(
                    accounts: s.overview!.accounts,
                    builder: (context, accounts) => _HomeAccounts(
                      accounts: accounts,
                      masked: masked,
                      grid: context.watch<HomeAccountsGridCubit>().state,
                    ),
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
    final loans = context.watch<NetWorthLoansCubit>().state;
    // A past month shows how it closed (#186), once that's loaded.
    final past = state.isCurrent ? null : state.past;
    final net = state.isCurrent
        ? WorthAt(state.overview!, state.people!).net(loans: loans)
        : past?.closed.net(loans: loans) ?? const <Currency, Money>{};
    final opened = past?.opened.net(loans: loans);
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
                            Text(
                              state.isCurrent ? l.netWorth : l.closingBalance,
                              style: muted,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: AlignmentDirectional.centerStart,
                              child: Opacity(
                                opacity: state.isCurrent || past != null
                                    ? 1
                                    : 0,
                                child: AmountText(
                                  net[currency] ?? Money.zero(currency),
                                  key: const Key('netWorth'),
                                  masked: masked,
                                  animated: true,
                                  style: context.text.headlineLarge,
                                ),
                              ),
                            ),
                            for (final m in others)
                              AmountText(
                                m,
                                masked: masked,
                                style: context.text.bodySmall,
                              ),
                            if (opened != null)
                              Text(
                                l.openedAt(
                                  _money(
                                    opened[currency] ?? Money.zero(currency),
                                  ),
                                ),
                                key: const Key('openedAt'),
                                style: muted,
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
              if (overall != null || state.isCurrent)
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
                          FitEnd(
                            child: Text(
                              l.budgetOf(_money(overall.limit)),
                              style: muted,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                )
              // A finished month without a budget gets no "Set a budget".
              else if (state.isCurrent)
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

/// Switches Home's accounts between a scrolling row and a grid (#194),
/// remembered. Shows the layout it switches to.
class _AccountsLayoutButton extends StatelessWidget {
  const _AccountsLayoutButton();

  @override
  Widget build(BuildContext context) {
    final grid = context.watch<HomeAccountsGridCubit>().state;
    final l = context.l10n;
    return IconButton(
      key: const Key('accountsLayout'),
      visualDensity: VisualDensity.compact,
      tooltip: grid ? l.accountsAsRow : l.accountsAsGrid,
      icon: Icon(
        grid ? AppIcons.accountsRow : AppIcons.accountsGrid,
        size: 18,
        color: context.colors.inkMuted,
      ),
      onPressed: () {
        Haptics.selection();
        context.read<HomeAccountsGridCubit>().set(!grid);
        getIt<Telemetry>().event('home_accounts_layout', {
          'to': grid ? 'row' : 'grid',
        });
      },
    );
  }
}

/// Every account at a glance, in the user's order with Add account last:
/// a scrolling row that keeps Recent in view (the default, #194), or two
/// columns of tiles (#187; a Play review: "in a rush, which account can I
/// pay from?").
class _HomeAccounts extends StatelessWidget {
  const _HomeAccounts({
    required this.accounts,
    required this.masked,
    required this.grid,
  });

  final List<AccountSummary> accounts;
  final bool masked;
  final bool grid;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final badgeSize = grid ? 36.0 : 40.0;
    Widget tile({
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
            padding: grid
                ? const EdgeInsetsDirectional.fromSTEB(
                    AppSpacing.m,
                    AppSpacing.m,
                    AppSpacing.s,
                    AppSpacing.m,
                  )
                : const EdgeInsetsDirectional.fromSTEB(
                    AppSpacing.m,
                    AppSpacing.s,
                    AppSpacing.l,
                    AppSpacing.s,
                  ),
            child: Row(
              mainAxisSize: grid ? MainAxisSize.max : MainAxisSize.min,
              children: [
                badge,
                SizedBox(width: grid ? AppSpacing.s : AppSpacing.m),
                if (grid)
                  Expanded(child: label)
                else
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

    final tiles = [
      for (final s in accounts)
        tile(
          key: Key('homeAccount-${s.account.id}'),
          onTap: () => context.push(Routes.account(s.account.id)),
          badge: AccountBadge.of(s.account, size: badgeSize),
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
              ShrinkToFit(
                alignment: AlignmentDirectional.centerStart,
                child: AmountText(
                  s.balance,
                  masked: masked,
                  style: context.text.titleSmall,
                ),
              ),
            ],
          ),
        ),
      tile(
        key: const Key('homeAddAccount'),
        onTap: () => addAccount(context),
        badge: TintedBadge(icon: AppIcons.plus, size: badgeSize),
        label: Text(
          context.l10n.addAccount,
          style: context.text.labelMedium,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    ];
    if (!grid) {
      // Sized by its content (large text too); every tile as tall as the
      // tallest. Few accounts, so no lazy list.
      return SingleChildScrollView(
        key: const Key('homeAccountsRow'),
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < tiles.length; i++) ...[
                if (i > 0) const SizedBox(width: AppSpacing.s),
                tiles[i],
              ],
            ],
          ),
        ),
      );
    }
    return Column(
      key: const Key('homeAccountsGrid'),
      children: [
        for (var i = 0; i < tiles.length; i += 2) ...[
          if (i > 0) const SizedBox(height: AppSpacing.s),
          // Both tiles of a row share its height.
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: tiles[i]),
                const SizedBox(width: AppSpacing.s),
                Expanded(
                  child: i + 1 < tiles.length
                      ? tiles[i + 1]
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
