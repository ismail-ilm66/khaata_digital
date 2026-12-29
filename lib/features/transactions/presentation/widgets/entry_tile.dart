import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/date_labels.dart';
import '../../../../core/money/money.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/context_x.dart';
import '../../../../core/widgets/amount_text.dart';
import '../../../../core/widgets/fit_end.dart';
import '../../../../core/widgets/app_icons.dart';
import '../../../../core/widgets/tinted_badge.dart';
import '../../../categories/presentation/category_badge.dart';
import '../../../people/presentation/person_badge.dart';
import '../../../settings/presentation/cubit/preference_cubits.dart';
import '../../domain/ledger_entry.dart';
import '../../domain/transaction_type.dart';

/// An account's statement around a list: each row's amount is its effect
/// on [accountId] (a transfer out is −), with the balance after it from
/// [after] (empty when the list isn't by date, where it means nothing),
/// shown as dots while balances are hidden.
class StatementRows {
  const StatementRows(this.accountId, this.after, {this.masked = false});

  final String accountId;
  final Map<String, Money> after;
  final bool masked;
}

/// What the user wrote is what they recognise: a note leads, with the
/// category under it. Transfers and udhaar keep accounts / the person.
bool _noteLeads(EntryView view) =>
    view.entry.type != TransactionType.transfer &&
    !view.isUdhaar &&
    view.entry.note.isNotEmpty;

/// A row's first line: the note, the category, the person, or From → To.
String entryTitle(BuildContext context, EntryView view) {
  final e = view.entry;
  if (e.type == TransactionType.transfer) {
    return '${view.accountName} → ${view.toAccountName ?? '—'}';
  }
  if (view.isUdhaar) return view.personName ?? context.l10n.person;
  return _noteLeads(view) ? e.note : context.categoryName(view.category);
}

/// One transaction in a list: badge, what it was (the note when there is
/// one), category and account, and amount. [showDate] puts the day first
/// in the subtitle, for lists without day headings (sorted by amount).
class EntryTile extends StatelessWidget {
  const EntryTile(
    this.view, {
    super.key,
    this.onTap,
    this.onLongPress,
    this.showDate = false,
    this.statement,
  });

  final EntryView view;
  final VoidCallback? onTap;

  /// The entry's actions (lists, #215).
  final VoidCallback? onLongPress;
  final bool showDate;
  final StatementRows? statement;

  @override
  Widget build(BuildContext context) {
    final e = view.entry;
    final c = context.colors;
    final transfer = e.type == TransactionType.transfer;

    final udhaar = view.isUdhaar;
    // Settings → Compact lists (#216): a smaller badge, less padding.
    final compact = context.watch<CompactListsCubit>().state;
    final badge = compact ? 32.0 : 40.0;
    final noteLeads = _noteLeads(view);
    final title = entryTitle(context, view);
    final subtitle = [
      if (showDate) context.dayLabel(e.occurredAt.toLocal()),
      if (view.pairedWith case final other?)
        e.type == TransactionType.income
            ? context.l10n.paidForMe(other)
            : context.l10n.paidByForMe(other)
      else if (udhaar)
        e.type == TransactionType.income
            ? context.l10n.iReceived
            : context.l10n.iGave,
      if (noteLeads)
        context.categoryName(view.category)
      else if (e.note.isNotEmpty)
        e.note,
      if (view.isSplitPart)
        context.l10n.splitPart(view.splitIndex, view.splitCount),
      // An account's own page needn't name it on every row.
      if (!transfer && statement == null) view.accountName,
    ].join(' · ');

    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.l,
          vertical: compact ? AppSpacing.xs + 2 : AppSpacing.m,
        ),
        child: Row(
          children: [
            transfer
                ? TintedBadge(icon: AppIcons.transfer, size: badge)
                : udhaar
                ? PersonBadge(view.personName ?? '?', size: badge)
                : CategoryBadge(view.category, size: badge),
            const SizedBox(width: kBadgeGap),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleSmall,
                  ),
                  if (subtitle.isNotEmpty ||
                      e.attachments.isNotEmpty ||
                      view.isSplitPart)
                    Row(
                      children: [
                        if (view.isSplitPart) ...[
                          Icon(
                            AppIcons.splitPart,
                            key: const Key('splitPartMark'),
                            size: 13,
                            color: c.inkMuted,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                        ],
                        if (e.attachments.isNotEmpty) ...[
                          Icon(AppIcons.receipt, size: 13, color: c.inkMuted),
                          const SizedBox(width: AppSpacing.xs),
                        ],
                        Expanded(
                          child: Text(
                            subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.bodySmall,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.s),
            if (statement case final s?)
              FitEnd(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    AmountText(
                      e.effectOn(s.accountId),
                      signed: true,
                      colored: !transfer && !udhaar,
                      style: context.text.titleSmall,
                    ),
                    if (s.after[e.id] case final after?)
                      AmountText(
                        after,
                        key: Key('balanceAfter-${e.id}'),
                        masked: s.masked,
                        style: context.text.bodySmall,
                      ),
                  ],
                ),
              )
            else
              FitEnd(child: EntryAmount(e, style: context.text.titleSmall)),
          ],
        ),
      ),
    );
  }
}

/// An entry's amount styled by what it does to "my money": expenses in ink
/// with a minus, income green with a plus. Transfers (between my own
/// accounts) and udhaar (a loan, not income) are never income-green.
class EntryAmount extends StatelessWidget {
  const EntryAmount(this.entry, {super.key, this.style});

  final LedgerEntry entry;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final neutral =
        entry.type == TransactionType.transfer || entry.personId != null;
    return AmountText(
      entry.signedAmount,
      signed: entry.type == TransactionType.income,
      colored: !neutral,
      style: style,
    );
  }
}
