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
import '../domain/home_card_style.dart';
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
import '../../../core/widgets/app_sheet.dart';
import '../domain/home_layout.dart';
import 'home_cubit.dart';
import 'home_sections.dart';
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
              // Once after updating: the Arrange Home spotlight (#204),
              // then nothing else this launch.
              final tried = await maybeIntroduceArrange(context);
              if (tried != null) {
                if (tried) _homeView.currentState?.arrangeFromTop();
                return;
              }
              // The notification dialog once (DECISIONS #165); then, on
              // later launches, a newer version.
              if (await askNotificationsOnce('home')) return;
              if (context.mounted) await maybeOfferUpdate(context);
            }),
        child: _HomeView(key: _homeView),
      ),
    );
  }
}

/// Lets the launch spotlight start arranging.
final _homeView = GlobalKey<_HomeViewState>();

class _HomeView extends StatefulWidget {
  const _HomeView({super.key});

  @override
  State<_HomeView> createState() => _HomeViewState();
}

/// Home shows the sections the user chose, in their order (#204).
/// Arranging (a long-press on any section, or Arrange Home at the bottom)
/// frames each one with a handle to drag and Hide; what isn't on Home
/// waits under Add to Home. Every change is saved as it's made.
class _HomeViewState extends State<_HomeView> {
  bool _arranging = false;
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// From the spotlight, which scrolled down to the button: arranging
  /// starts at the top, where the handles are.
  void arrangeFromTop() {
    _arrange(true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(0, duration: AppMotion.slow, curve: AppMotion.out);
      }
    });
  }

  void _arrange(bool on) {
    if (on == _arranging) return;
    Haptics.selection();
    if (on) getIt<Telemetry>().event('home_arrange', {'step': 'open'});
    setState(() => _arranging = on);
  }

  void _save(HomeLayout layout, String step) {
    getIt<Telemetry>().event('home_arrange', {'step': step});
    context.read<HomeLayoutCubit>().set(layout);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final s = context.watch<HomeCubit>().state;
    final layout = context.watch<HomeLayoutCubit>().state;
    final cycle = context.watch<BudgetCycleCubit>().state;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final hour = DateTime.now().hour;
    final sections = layout.sections;

    return PopScope(
      canPop: !_arranging,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _arrange(false);
      },
      child: PageScaffold(
        controller: _scroll,
        subtitle: _arranging
            ? l.arrangeHomeHint
            : hour < 12
            ? l.greetingMorning
            : hour < 17
            ? l.greetingAfternoon
            : l.greetingEvening,
        // This month (it follows the month-start setting), on one line.
        fitTitle: true,
        title: _arranging
            ? l.arrangeHome
            : s.cycle == null
            ? ''
            : cycle.label(s.cycle!, locale: locale, long: true),
        onRefresh: _arranging
            ? null
            : () async {
                Haptics.selection();
                await getIt<AppRefresh>().recurring();
              },
        trailing: _arranging
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!layout.isStandard)
                    TextButton(
                      key: const Key('homeReset'),
                      onPressed: () => _save(HomeLayout.standard, 'reset'),
                      child: Text(l.homeReset),
                    ),
                  FilledButton(
                    key: const Key('homeArrangeDone'),
                    // Header-sized, not the theme's full-width button.
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(64, 44),
                    ),
                    onPressed: () => _arrange(false),
                    child: Text(l.done),
                  ),
                ],
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  KeyedSubtree(
                    key: TourTargets.eye,
                    child: const BalanceEyeButton(),
                  ),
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
          if (!s.loading && !_arranging)
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
              // Built whole, not as they scroll in (at most eleven
              // sections): the Arrange Home button at the bottom must exist
              // for the tour and the launch spotlight to scroll to it.
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (i, section) in sections.indexed)
                      GestureDetector(
                        key: ValueKey(section),
                        onLongPress: () => _arrange(true),
                        child: _HomeSection(
                          section,
                          state: s,
                          layout: layout,
                          // The card sits closer to the shortcuts under it.
                          // Tighter than other pages (#228, user
                          // screenshot).
                          gap:
                              section == HomeSection.summary &&
                                  sections.elementAtOrNull(i + 1) ==
                                      HomeSection.quickActions
                              ? AppSpacing.m
                              : AppSpacing.l,
                        ),
                      ),
                    Center(
                      child: KeyedSubtree(
                        key: TourTargets.arrange,
                        child: TextButton.icon(
                          key: const Key('arrangeHome'),
                          onPressed: () => _arrange(true),
                          icon: const Icon(AppIcons.edit, size: 18),
                          label: Text(l.arrangeHome),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (!s.loading && _arranging) ...[
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
              sliver: SliverReorderableList(
                itemCount: sections.length,
                onReorder: (from, to) => _save(
                  layout.move(sections[from], to > from ? to - 1 : to),
                  'move',
                ),
                proxyDecorator: (child, _, _) =>
                    Material(color: Colors.transparent, child: child),
                itemBuilder: (context, i) {
                  final section = sections[i];
                  return _ArrangeFrame(
                    key: ValueKey(section),
                    index: i,
                    section: section,
                    onHide: () => _save(layout.hide(section), 'hide'),
                    onChoose: section == HomeSection.quickActions
                        ? () => _chooseActions(context)
                        : null,
                    // A lifted section is drawn above the page, outside
                    // Home's providers: it brings Home's cubit along.
                    child: BlocProvider.value(
                      value: context.read<HomeCubit>(),
                      child: _HomeSection(
                        section,
                        state: s,
                        layout: layout,
                        arranging: true,
                        gap: 0,
                      ),
                    ),
                  );
                },
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.page,
                AppSpacing.l,
                AppSpacing.page,
                0,
              ),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _AddToHome(
                      hidden: layout.hidden,
                      onAdd: (section) => _save(layout.show(section), 'add'),
                    ),
                    // Down here too, so a long Home needn't scroll back up.
                    FilledButton(
                      key: const Key('homeArrangeDoneBottom'),
                      onPressed: () => _arrange(false),
                      child: Text(l.done),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Which quick actions show; never fewer than [QuickAction.fewest].
  Future<void> _chooseActions(BuildContext context) => showAppSheet<void>(
    context,
    name: 'quick_actions',
    title: context.l10n.homeSectionQuickActions,
    builder: (_) => BlocBuilder<HomeLayoutCubit, HomeLayout>(
      bloc: context.read<HomeLayoutCubit>(),
      builder: (context, layout) {
        final c = context.colors;
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final a in QuickAction.values)
              CheckboxListTile(
                key: Key('chooseAction-${a.name}'),
                value: layout.actions.contains(a),
                secondary: TintedBadge(
                  icon: a.icon,
                  color: a.color(context),
                  size: 36,
                ),
                title: Text(a.label(context.l10n)),
                onChanged:
                    layout.actions.contains(a) &&
                        layout.actions.length <= QuickAction.fewest
                    ? null
                    : (_) => _save(layout.toggle(a), 'actions'),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.s,
                AppSpacing.xl,
                0,
              ),
              child: Text(
                context.l10n.quickActionsAtLeast(QuickAction.fewest),
                style: context.text.bodySmall!.copyWith(color: c.inkMuted),
              ),
            ),
          ],
        );
      },
    ),
  );
}

/// A text button no taller than a section label (Home's "See all").
final _compactButton = TextButton.styleFrom(
  minimumSize: const Size(0, 32),
  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s),
  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
  visualDensity: VisualDensity.compact,
);

/// One of Home's sections, with [gap] under it.
class _HomeSection extends StatelessWidget {
  const _HomeSection(
    this.section, {
    required this.state,
    required this.layout,
    required this.gap,
    this.arranging = false,
  });

  final HomeSection section;
  final HomeState state;
  final HomeLayout layout;
  final double gap;

  /// Shown framed and untappable, even when empty.
  final bool arranging;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final s = state;
    final masked = context.watch<HideBalanceCubit>().state.masked;
    final Widget child = switch (section) {
      HomeSection.summary => Builder(
        builder: (context) {
          final h = s.history(context.watch<BudgetCycleCubit>().state);
          final home = context.read<HomeCubit>();
          return MonthSwipe(
            available: h.available,
            back: h.back,
            onStep: home.step,
            onBackToNow: home.showCurrent,
            where: 'home',
            child: _SummaryCard(state: s, masked: masked, tour: !arranging),
          );
        },
      ),
      HomeSection.quickActions => QuickActions(actions: layout.actions),
      HomeSection.accounts => Section(
        key: arranging ? null : TourTargets.accounts,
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
      HomeSection.attention => NeedsAttention(
        state: s,
        masked: masked,
        onHome: layout.sections,
        editing: arranging,
      ),
      HomeSection.recent => Section(
        title: l.recent,
        trailing: s.recent!.isEmpty
            ? null
            : TextButton(
                key: const Key('homeSeeAll'),
                onPressed: () => context.go(Routes.transactions),
                // No taller than the label beside it.
                style: _compactButton,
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
                      onTap: () => context.push(Routes.entry(v.entry.id)),
                    ),
                ],
              ),
      ),
      HomeSection.spending => HomeSpending(state: s, masked: masked),
      HomeSection.people => HomePeople(state: s, masked: masked),
      HomeSection.warranties => HomeWarranties(state: s),
      HomeSection.toPay => HomeToPay(state: s),
      HomeSection.recurring => HomeRecurring(state: s, masked: masked),
      HomeSection.budgets => HomeBudgets(state: s, masked: masked),
    };
    // Sections space themselves; the card and the shortcuts are padded.
    final spaced = switch (section) {
      HomeSection.summary || HomeSection.quickActions => Padding(
        padding: EdgeInsets.only(bottom: gap),
        child: child,
      ),
      _ => SectionGap(gap: gap, child: child),
    };
    return arranging ? IgnorePointer(child: spaced) : spaced;
  }
}

/// A section while arranging Home: a handle to drag it by and Hide above
/// it (and Choose, for the quick actions), the section itself outlined.
class _ArrangeFrame extends StatelessWidget {
  const _ArrangeFrame({
    super.key,
    required this.index,
    required this.section,
    required this.onHide,
    required this.child,
    this.onChoose,
  });

  final int index;
  final HomeSection section;
  final VoidCallback onHide;
  final VoidCallback? onChoose;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final title = section.title(l);
    final onBrand = Theme.of(context).colorScheme.onPrimary;
    final compact = ButtonStyle(
      visualDensity: VisualDensity.compact,
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: AppSpacing.m),
      ),
    );
    return Padding(
      key: Key('arrange-${section.name}'),
      padding: const EdgeInsets.only(bottom: AppSpacing.l),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              // The name gives way to Choose and Hide on a narrow phone.
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: ReorderableDragStartListener(
                    index: index,
                    child: Semantics(
                      label: l.homeMove(title),
                      child: Container(
                        key: Key('arrangeHandle-${section.name}'),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.m,
                          vertical: AppSpacing.s,
                        ),
                        decoration: BoxDecoration(
                          color: c.brand,
                          borderRadius: BorderRadius.circular(AppRadii.l),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(AppIcons.dragHandle, size: 16, color: onBrand),
                            const SizedBox(width: AppSpacing.xs),
                            Flexible(
                              child: Text(
                                l.homeMoveHandle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.text.labelMedium!.copyWith(
                                  color: onBrand,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              if (onChoose != null)
                TextButton(
                  key: const Key('chooseActions'),
                  style: compact,
                  onPressed: onChoose,
                  child: Text(l.quickActionsChoose),
                ),
              TextButton.icon(
                key: Key('hide-${section.name}'),
                style: compact,
                onPressed: onHide,
                icon: const Icon(AppIcons.hide, size: 16),
                label: Text(l.homeHide),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadii.m + AppSpacing.s),
              border: Border.all(
                color: c.brand.withValues(alpha: 0.35),
                width: 1.5,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.s),
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}

/// While arranging: what isn't on Home, each with its line, a tap away.
class _AddToHome extends StatelessWidget {
  const _AddToHome({required this.hidden, required this.onAdd});

  final List<HomeSection> hidden;
  final void Function(HomeSection) onAdd;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Section(
      key: const Key('addToHome'),
      title: l.addToHome,
      child: hidden.isEmpty
          ? Padding(
              padding: const EdgeInsetsDirectional.only(start: AppSpacing.xs),
              child: Text(
                l.homeAllShown,
                style: context.text.bodyMedium!.copyWith(
                  color: context.colors.inkMuted,
                ),
              ),
            )
          : SurfaceCard(
              children: [
                for (final section in hidden)
                  InkWell(
                    key: Key('addToHome-${section.name}'),
                    borderRadius: BorderRadius.circular(AppRadii.s),
                    onTap: () => onAdd(section),
                    child: SettingTile(
                      icon: AppIcons.plus,
                      title: section.title(l),
                      subtitle: section.about(l),
                    ),
                  ),
              ],
            ),
    );
  }
}

/// Net worth leads; beside it, the month's money in and out; under it, the
/// overall budget's bar with what's left, or a way to set one. The month
/// is the one in the header. Every figure opens what's behind it.
class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.state,
    required this.masked,
    this.tour = true,
  });

  final HomeState state;
  final bool masked;

  /// Carries the tour's key; not while arranging, where a lifted copy is
  /// drawn as well.
  final bool tour;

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

    // Settings → Home card (#226): the deep green puts In and Out in
    // columns and the budget under a divider, as a bar instead of a ring.
    final deep =
        context.watch<HomeCardStyleCubit>().state == HomeCardStyle.deep;

    return HeroCard(
      deep: deep,
      // Read colours and text styles under the card (white on the green).
      child: Builder(
        builder: (context) {
          final c = context.colors;
          final muted = context.text.bodySmall!.copyWith(color: c.inkMuted);
          // "In Rs 185,000": a label and its amount, opening the month's
          // entries of that kind (#206). Deep: an arrow and the label over
          // the amount, filling its column.
          Widget flow(
            Key key,
            String label,
            Widget amount,
            VoidCallback onTap, {
            bool incoming = true,
          }) => _Figure(
            key: key,
            onTap: onTap,
            // On its own line the amount still shrinks to fit a narrow
            // phone at large text.
            child: deep
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          _FlowChip(incoming: incoming),
                          const SizedBox(width: AppSpacing.s),
                          Flexible(
                            child: Text(
                              label,
                              style: context.text.bodyMedium!.copyWith(
                                color: c.inkMuted,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: amount,
                      ),
                    ],
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        label,
                        style: context.text.bodyMedium!.copyWith(
                          color: c.inkMuted,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: amount,
                        ),
                      ),
                    ],
                  ),
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Net worth, and beside it how much of the month's budget is
              // used (#206). The tour's "your month" step points here: the
              // whole card is too tall for its callout on a small phone in
              // Urdu.
              Row(
                key: tour ? TourTargets.summary : null,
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
                              opacity: state.isCurrent || past != null ? 1 : 0,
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
                  if (overall != null && !deep) ...[
                    const SizedBox(width: AppSpacing.m),
                    _Figure(
                      key: const Key('homeBudgets'),
                      onTap: () => context.push(Routes.budgets),
                      child: BudgetRing(overall),
                    ),
                  ],
                ],
              ),
              SizedBox(height: deep ? AppSpacing.m : AppSpacing.s),
              // Loans are left out, as everywhere money in or out is
              // counted. A long pair wraps rather than cutting off; deep
              // gives each its own column.
              _FlowPair(
                columns: deep,
                children: [
                  flow(
                    const Key('statIncome'),
                    l.moneyIn,
                    AmountText(
                      income,
                      masked: masked,
                      style: context.text.titleMedium,
                    ),
                    () => _show(context, l.income, {TransactionType.income}),
                  ),
                  flow(
                    const Key('statSpent'),
                    l.moneyOut,
                    AmountText(
                      spent,
                      key: const Key('spent'),
                      masked: masked,
                      animated: true,
                      style: context.text.titleMedium,
                    ),
                    () => _show(context, l.spent, {TransactionType.expense}),
                    incoming: false,
                  ),
                ],
              ),
              if (deep) ...[
                const SizedBox(height: AppSpacing.m),
                Divider(height: 1, thickness: 1, color: c.line),
                const SizedBox(height: AppSpacing.s),
              ],
              if (overall != null)
                _Figure(
                  key: const Key('homeBudgetLine'),
                  onTap: () => context.push(Routes.budgets),
                  // Side by side when they fit; with large text the budget
                  // goes to its own line rather than shrinking either.
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        spacing: AppSpacing.s,
                        children: [
                          Text(
                            _leftLabel(context, overall),
                            style: context.text.bodySmall!.copyWith(
                              color: c.ink,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(l.budgetOf(_money(overall.limit)), style: muted),
                        ],
                      ),
                      if (deep) ...[
                        const SizedBox(height: AppSpacing.s),
                        BudgetBar(overall, height: 5),
                      ],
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
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            budgets.isEmpty ? l.setBudget : l.budgets,
                            style: context.text.labelLarge!.copyWith(
                              color: c.ink,
                            ),
                          ),
                          if (deep) ...[
                            const SizedBox(width: AppSpacing.xs),
                            Icon(AppIcons.arrowRight, size: 14, color: c.ink),
                          ],
                        ],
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

/// Money in and out on the summary card: wrapping side by side, or
/// (deep card) two equal columns.
class _FlowPair extends StatelessWidget {
  const _FlowPair({required this.columns, required this.children});

  final bool columns;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    if (!columns) {
      return Wrap(spacing: AppSpacing.l, children: children);
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const SizedBox(width: AppSpacing.m),
          Expanded(child: children[i]),
        ],
      ],
    );
  }
}

/// The small round arrow beside In or Out on the deep card.
class _FlowChip extends StatelessWidget {
  const _FlowChip({required this.incoming});

  final bool incoming;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = incoming ? c.income : c.danger;
    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        shape: BoxShape.circle,
      ),
      child: Icon(
        incoming ? AppIcons.arrowDownLeft : AppIcons.arrowUpRight,
        size: 12,
        color: color,
      ),
    );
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
      // No taller than the label beside it (#228).
      constraints: const BoxConstraints.tightFor(width: 40, height: 32),
      padding: EdgeInsets.zero,
      style: const ButtonStyle(tapTargetSize: MaterialTapTargetSize.shrinkWrap),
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
