import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/injection.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/context_x.dart';
import '../../../core/widgets/amount_text.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/page_scaffold.dart';
import '../../../core/widgets/paged_scroll_listener.dart';
import '../../../core/widgets/surface_card.dart';
import '../../../core/widgets/watch.dart';
import '../../security/presentation/reveal_balances.dart';
import '../../settings/presentation/cubit/preference_cubits.dart';
import '../../transactions/domain/entry_query.dart';
import '../../transactions/presentation/list/entry_list.dart';
import '../../transactions/presentation/list/filter_bar.dart';
import '../../transactions/presentation/list/kind_pills.dart';
import '../../transactions/presentation/list/transaction_list_bloc.dart';
import '../../transactions/presentation/widgets/entry_tile.dart';
import '../domain/account.dart';
import 'account_badge.dart';
import 'account_form_cubit.dart';
import 'account_form_screen.dart';
import 'account_report.dart';

/// One account's statement (DECISIONS #166): its balance and this month's
/// money in and out, then its entries, newest first, each with the
/// balance after it, sorted and filtered like the Transactions tab. Share
/// sends its statement as a PDF (#181); the pencil edits the account.
class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    return Watch<AccountStatement?>(
      () => getIt<AccountsRepository>().watchStatement(id),
      sourceKey: id,
      builder: (context, s) => s == null
          ? const Scaffold(body: Center(child: CircularProgressIndicator()))
          : BlocProvider(
              create: (_) =>
                  getIt<TransactionListBloc>()
                    ..add(ListStarted(EntryQuery(accountIds: {id}))),
              child: _AccountView(s),
            ),
    );
  }
}

class _AccountView extends StatelessWidget {
  const _AccountView(this.statement);

  final AccountStatement statement;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final a = statement.account;
    final state = context.watch<TransactionListBloc>().state;
    final bloc = context.read<TransactionListBloc>();
    final masked = context.watch<HideBalanceCubit>().state.masked;
    final q = state.query;
    void filter(EntryQuery next) => bloc.add(FiltersChanged(next));

    return PagedScrollListener(
      onNearEnd: () => bloc.add(const MoreRequested()),
      child: PageScaffold(
        title: a.name,
        subtitle: [
          context.accountTypeName(a.type),
          a.currency.code,
        ].join(' · '),
        // The eye as on Home: balances shown or hidden for the session.
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (statement.moves.isNotEmpty || !a.openingBalance.isZero) ...[
              HeaderButton(
                key: const Key('shareAccount'),
                icon: AppIcons.share,
                tooltip: l.shareReport,
                onPressed: () => showAccountReportSheet(context, statement),
              ),
              const SizedBox(width: AppSpacing.s),
            ],
            const BalanceEyeButton(buttonKey: Key('accountEye')),
            const SizedBox(width: AppSpacing.s),
            HeaderButton(
              key: const Key('editAccount'),
              icon: AppIcons.edit,
              tooltip: l.editAccount,
              onPressed: () async {
                final done = await context.push<AccountFormStatus>(
                  Routes.accountForm,
                  extra: AccountFormArgs(account: a),
                );
                // Archived: back to the list, where it now sits under Archived.
                if (done == AccountFormStatus.archived && context.mounted) {
                  context.pop();
                }
              },
            ),
          ],
        ),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
            sliver: SliverToBoxAdapter(
              child: _BalanceCard(statement, masked: masked),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 56,
              child: ListView(
                key: const Key('accountKinds'),
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.page,
                  AppSpacing.m,
                  AppSpacing.page,
                  0,
                ),
                children: [
                  SortPill(query: q, onChanged: filter),
                  const SizedBox(width: AppSpacing.s),
                  ...kindPills(context, q, filter),
                ],
              ),
            ),
          ),
          if (state.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyState(
                icon: AppIcons.transactions.filled,
                title: q.hasFilters || EntryKind.of(q) != EntryKind.all
                    ? l.noMatches
                    : l.noTransactions,
                message: l.noMatchesBody,
              ),
            )
          else
            EntryListSlivers(
              days: state.days,
              flat: !q.sort.byDate,
              statement: StatementRows(
                a.id,
                // The balance after a row only reads right in date order.
                q.sort.byDate ? statement.after : const {},
                masked: masked,
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xxl)),
        ],
      ),
    );
  }
}

/// The balance now, and this month's money in and out of the account.
class _BalanceCard extends StatelessWidget {
  const _BalanceCard(this.statement, {required this.masked});

  final AccountStatement statement;
  final bool masked;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final cycle = context.watch<BudgetCycleCubit>().state;
    final month = cycle.rangeFor(DateTime.now());
    Widget figure(String label, Widget amount) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('$label ', style: context.text.bodySmall),
        amount,
      ],
    );
    return SurfaceCard(
      key: const Key('accountBalance'),
      children: [
        // Full width: the card centres what it holds.
        SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.accountBalance, style: context.text.bodySmall),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: AmountText(
                  statement.balance,
                  masked: masked,
                  style: context.text.headlineMedium,
                ),
              ),
              const SizedBox(height: AppSpacing.s),
              Wrap(
                spacing: AppSpacing.l,
                runSpacing: AppSpacing.xs,
                children: [
                  figure(
                    l.moneyInThisMonth,
                    AmountText(
                      statement.moneyIn(month),
                      masked: masked,
                      style: context.text.labelLarge?.copyWith(color: c.income),
                    ),
                  ),
                  figure(
                    l.moneyOut,
                    AmountText(
                      statement.moneyOut(month),
                      masked: masked,
                      style: context.text.labelLarge,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
