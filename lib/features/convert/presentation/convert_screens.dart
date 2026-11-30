import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/injection.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/money/money.dart';
import '../../../core/money/money_format.dart';
import '../../../core/router/routes.dart';
import '../../../core/telemetry/telemetry.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/context_x.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/page_scaffold.dart';
import '../../../core/widgets/pill_button.dart';
import '../../../core/widgets/surface_card.dart';
import '../../accounts/domain/account_type.dart';
import '../../accounts/presentation/account_badge.dart';
import '../data/account_person_converter.dart';

/// Account → person: what becomes what, the account the person's own
/// payments go through, and the result, before anything changes
/// (DECISIONS #168, owner chose option A).
class ToPersonScreen extends StatefulWidget {
  const ToPersonScreen({super.key, required this.accountId});

  final String accountId;

  @override
  State<ToPersonScreen> createState() => _ToPersonScreenState();
}

class _ToPersonScreenState extends State<ToPersonScreen> {
  final _converter = getIt<AccountPersonConverter>();
  late final Future<AccountToPersonPlan> _plan = _converter.planToPerson(
    widget.accountId,
  );
  String? _through;
  bool _busy = false;

  Future<void> _go(AccountToPersonPlan plan) async {
    final l = context.l10n;
    setState(() => _busy = true);
    try {
      final id = await _converter.toPerson(
        widget.accountId,
        throughId: plan.needsThrough ? _through ?? plan.through.first.id : null,
      );
      getIt<Telemetry>().event('convert', {'to': 'person'});
      if (!mounted) return;
      // The account's pages are gone: back to the start, then the person.
      Navigator.of(context).popUntil((r) => r.isFirst);
      showToast(context, l.convertDonePerson(plan.account.name));
      await context.push(Routes.person(id));
    } catch (e) {
      debugPrint('Kharcha: account → person failed: $e');
      if (!mounted) return;
      setState(() => _busy = false);
      showToast(context, l.convertFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return FutureBuilder<AccountToPersonPlan>(
      future: _plan,
      builder: (context, snap) {
        final plan = snap.data;
        if (plan == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final name = plan.account.name;
        final through = _through ?? plan.through.firstOrNull?.id;
        final throughName = plan.through
            .where((a) => a.id == through)
            .firstOrNull
            ?.name;
        return _Review(
          title: l.moveToPeople(name),
          intro: plan.joins == null
              ? l.moveToPeopleIntro(name)
              : l.moveToPeopleJoins(name),
          rows: [
            if (plan.transfers > 0)
              (
                l.convertTransfersCount(plan.transfers),
                l.convertLoansWith(name),
              ),
            if (!plan.account.openingBalance.isZero)
              (l.convertStarting, l.convertStartingOf(name)),
            if (plan.paidByThem > 0)
              (
                l.convertPaidByCount(plan.paidByThem, name),
                l.convertBorrowedSpent,
              ),
            if (plan.adjustments > 0)
              (l.convertCorrectionsCount(plan.adjustments), l.convertWriteOffs),
          ],
          choice: plan.needsThrough && plan.block == null
              ? _Choice(
                  title: l.convertThroughTitle(name),
                  hint: throughName == null
                      ? null
                      : l.convertThroughHint(throughName),
                  children: [
                    for (final a in plan.through)
                      PillButton(
                        key: Key('through-${a.name}'),
                        label: a.name,
                        leading: AccountBadge.of(a, size: 20),
                        selected: a.id == through,
                        onTap: () => setState(() => _through = a.id),
                      ),
                  ],
                )
              : null,
          after: [
            if (plan.after.isEmpty) l.personSettled(name),
            for (final m in plan.after.values) _owes(l, name, m),
          ],
          blocked: switch (plan.block) {
            null => null,
            ConvertBlock.repeating => l.convertBlockedRepeating(name),
            ConvertBlock.currencies => l.convertBlockedCurrencies(name),
            ConvertBlock.noThroughAccount => l.convertBlockedNoThrough(
              plan.account.currency.code,
              name,
            ),
            ConvertBlock.nameTaken => l.convertBlockedName(name),
          },
          action: l.moveToPeople(name),
          busy: _busy,
          onConfirm: () => _go(plan),
        );
      },
    );
  }
}

/// Person → account: the same review, the other way round.
class ToAccountScreen extends StatefulWidget {
  const ToAccountScreen({super.key, required this.personId});

  final String personId;

  @override
  State<ToAccountScreen> createState() => _ToAccountScreenState();
}

class _ToAccountScreenState extends State<ToAccountScreen> {
  final _converter = getIt<AccountPersonConverter>();
  late final Future<PersonToAccountPlan> _plan = _converter.planToAccount(
    widget.personId,
  );
  AccountType _type = AccountType.wallet;
  bool _busy = false;

  Future<void> _go(PersonToAccountPlan plan) async {
    final l = context.l10n;
    setState(() => _busy = true);
    try {
      final id = await _converter.toAccount(widget.personId, _type);
      getIt<Telemetry>().event('convert', {'to': 'account'});
      if (!mounted) return;
      Navigator.of(context).popUntil((r) => r.isFirst);
      showToast(context, l.convertDoneAccount(plan.person.name));
      await context.push(Routes.account(id));
    } catch (e) {
      debugPrint('Kharcha: person → account failed: $e');
      if (!mounted) return;
      setState(() => _busy = false);
      showToast(context, l.convertFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return FutureBuilder<PersonToAccountPlan>(
      future: _plan,
      builder: (context, snap) {
        final plan = snap.data;
        if (plan == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final name = plan.person.name;
        final opening = plan.person.opening;
        return _Review(
          title: l.moveToAccounts(name),
          intro: l.moveToAccountsIntro(name),
          rows: [
            if (plan.loans > 0)
              (l.convertLoansCount(plan.loans), l.convertTransfersWith(name)),
            if (opening != null && !opening.isZero)
              (l.convertStarting, l.convertStartingAccount),
            if (plan.writeOffs > 0)
              (l.convertWriteOffsCount(plan.writeOffs), l.convertCorrections),
          ],
          choice: plan.block == null
              ? _Choice(
                  title: l.convertAccountType,
                  children: [
                    for (final t in AccountType.values)
                      PillButton(
                        key: Key('type-${t.name}'),
                        label: context.accountTypeName(t),
                        selected: t == _type,
                        onTap: () => setState(() => _type = t),
                      ),
                  ],
                )
              : null,
          after: ['$name · ${const MoneyFormat().format(plan.after)}'],
          blocked: switch (plan.block) {
            null => null,
            ConvertBlock.repeating => l.convertBlockedRepeating(name),
            ConvertBlock.currencies => l.convertBlockedCurrencies(name),
            ConvertBlock.noThroughAccount => null,
            ConvertBlock.nameTaken => l.convertBlockedName(name),
          },
          action: l.moveToAccounts(name),
          busy: _busy,
          onConfirm: () => _go(plan),
        );
      },
    );
  }
}

/// "Ali owes you Rs 2,300", "You owe Ali …" or "Ali is settled".
String _owes(AppLocalizations l, String name, Money m) {
  final amount = const MoneyFormat().format(m.abs());
  return m.isZero
      ? l.personSettled(name)
      : m.isPositive
      ? l.personOwesYou(name, amount)
      : l.youOwePerson(name, amount);
}

class _Choice {
  const _Choice({required this.title, required this.children, this.hint});

  final String title;
  final String? hint;
  final List<Widget> children;
}

/// The page both ways share: intro, what becomes what, one choice, the
/// result, the backup note and the button (or why it can't be done).
class _Review extends StatelessWidget {
  const _Review({
    required this.title,
    required this.intro,
    required this.rows,
    required this.after,
    required this.action,
    required this.busy,
    required this.onConfirm,
    this.choice,
    this.blocked,
  });

  final String title;
  final String intro;
  final List<(String, String)> rows;
  final _Choice? choice;
  final List<String> after;
  final String? blocked;
  final String action;
  final bool busy;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    return PageScaffold(
      title: title,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
          sliver: SliverList.list(
            children: [
              Text(intro, style: context.text.bodyMedium),
              const SizedBox(height: AppSpacing.m),
              if (rows.isNotEmpty)
                SurfaceCard(
                  key: const Key('convertRows'),
                  children: [
                    for (final (from, to) in rows)
                      Row(
                        children: [
                          Expanded(
                            child: Text(from, style: context.text.bodyMedium),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.s,
                            ),
                            child: Text(
                              Directionality.of(context) == TextDirection.rtl
                                  ? '←'
                                  : '→',
                              style: TextStyle(color: c.inkMuted),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              to,
                              textAlign: TextAlign.end,
                              style: context.text.titleSmall,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              if (choice case final ch?) ...[
                const SizedBox(height: AppSpacing.m),
                SurfaceCard(
                  key: const Key('convertChoice'),
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(ch.title, style: context.text.titleSmall),
                        const SizedBox(height: AppSpacing.s),
                        Wrap(
                          spacing: AppSpacing.s,
                          runSpacing: AppSpacing.s,
                          children: ch.children,
                        ),
                        if (ch.hint != null) ...[
                          const SizedBox(height: AppSpacing.s),
                          Text(ch.hint!, style: context.text.bodySmall),
                        ],
                      ],
                    ),
                  ],
                ),
              ],
              const SizedBox(height: AppSpacing.m),
              SurfaceCard(
                key: const Key('convertAfter'),
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l.convertAfter, style: context.text.bodySmall),
                        for (final line in after)
                          Text(line, style: context.text.titleMedium),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.m),
              if (blocked != null)
                Text(
                  blocked!,
                  key: const Key('convertBlocked'),
                  style: context.text.bodyMedium!.copyWith(color: c.danger),
                )
              else ...[
                Text(l.convertBackupNote, style: context.text.bodySmall),
                const SizedBox(height: AppSpacing.l),
                FilledButton(
                  key: const Key('convertGo'),
                  onPressed: busy ? null : onConfirm,
                  child: busy
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(action),
                ),
              ],
              const SizedBox(height: AppSpacing.xxl),
            ],
          ),
        ),
      ],
    );
  }
}
