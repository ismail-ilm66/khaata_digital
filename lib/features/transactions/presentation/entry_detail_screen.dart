import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/injection.dart';
import '../../../core/l10n/date_labels.dart';
import '../../../core/money/fixed_point.dart';
import '../../../core/money/money.dart';
import '../../../core/money/money_format.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/context_x.dart';
import '../../../core/widgets/amount_text.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/page_scaffold.dart';
import '../../../core/widgets/section.dart';
import '../../../core/widgets/surface_card.dart';
import '../../../core/widgets/tinted_badge.dart';
import '../../categories/presentation/category_badge.dart';
import '../../warranties/domain/warranty.dart';
import '../../warranties/presentation/warranty_widgets.dart';
import '../domain/ledger_entry.dart';
import '../domain/transaction_type.dart';
import '../domain/transactions_repository.dart';
import 'form/entry_editor_screen.dart';
import 'widgets/entry_actions.dart';
import 'widgets/entry_tile.dart';
import 'widgets/receipts.dart';
import '../../../core/widgets/watch.dart';
import '../../../core/widgets/fit_end.dart';

/// One transaction in full, with its receipts (spec 3.2 #4 "tap → detail").
class EntryDetailScreen extends StatelessWidget {
  const EntryDetailScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    // Wrapped so "not loaded yet" (null) and "gone" (`view` null) differ.
    return Watch<({EntryView? view})>(
      () => getIt<TransactionsRepository>()
          .watchOne(id)
          .map((view) => (view: view)),
      sourceKey: id,
      builder: (context, loaded) {
        final view = loaded?.view;
        if (view == null) {
          // Deleted elsewhere (e.g. taken out of a split while editing):
          // nothing left to show here.
          if (loaded != null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (context.mounted) Navigator.maybePop(context);
            });
          }
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return _Detail(view);
      },
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail(this.view);

  final EntryView view;

  Future<void> _delete(BuildContext context) async {
    final repo = getIt<TransactionsRepository>();
    final id = view.entry.id;
    final messenger = ScaffoldMessenger.of(context);
    final l = context.l10n;
    final sure = await confirmDeleteEntry(context, view);
    if (!sure || !context.mounted) return;
    Navigator.pop(context);
    await repo.delete(id);
    messenger.undo(
      message: l.deleted,
      undoLabel: l.undo,
      onUndo: () => repo.restore(id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final e = view.entry;
    final l = context.l10n;
    final c = context.colors;
    final transfer = e.type == TransactionType.transfer;
    final receipts = [for (final a in e.attachments) ReceiptRef.stored(a)];

    return PageScaffold(
      title: transfer
          ? l.transferTitle
          : view.isUdhaar
          ? view.personName ?? l.person
          : context.categoryName(view.category),
      subtitle: context.longDateTime(e.occurredAt.toLocal()),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
          sliver: SliverList.list(
            children: [
              SurfaceCard(
                padding: const EdgeInsets.all(AppSpacing.xl),
                children: [
                  Column(
                    children: [
                      transfer
                          ? TintedBadge(icon: AppIcons.transfer, size: 56)
                          : CategoryBadge(view.category, size: 56),
                      const SizedBox(height: AppSpacing.m),
                      ShrinkToFit(
                        child: EntryAmount(e, style: context.text.displaySmall),
                      ),
                      if (e.toAmount != null) ...[
                        const SizedBox(height: AppSpacing.xs),
                        ShrinkToFit(
                          child: AmountText(
                            e.toAmount!,
                            style: context.text.titleMedium!.copyWith(
                              color: c.inkMuted,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
              if (view.isSplitPart) ...[
                const SizedBox(height: AppSpacing.l),
                _SplitParts(view),
              ],
              if (view.peoplePair case final pair?) ...[
                const SizedBox(height: AppSpacing.l),
                SurfaceCard(
                  key: const Key('peoplePair'),
                  children: [
                    InfoTile(
                      icon: AppIcons.transfer,
                      label: l.betweenPeople,
                      value: Text(
                        l.paidForYouAmount(
                          pair.from,
                          pair.to,
                          const MoneyFormat().format(e.amount),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: AppSpacing.l),
              SurfaceCard(
                children: [
                  InfoTile(
                    icon: transfer
                        ? AppIcons.transfer
                        : AppIcons.accounts.filled,
                    label: transfer
                        ? '${l.fromAccount} → ${l.toAccount}'
                        : l.account,
                    value: Text(
                      transfer
                          ? '${view.accountName} → ${view.toAccountName}'
                          : view.accountName,
                    ),
                  ),
                  if (e.fxRateMicros != null)
                    InfoTile(
                      icon: AppIcons.transfer,
                      label: l.exchangeRate,
                      value: Text(
                        l.rateLabel(
                          e.amount.currency.code,
                          FixedPoint.format(
                            e.fxRateMicros!,
                            Money.rateScale,
                          ).replaceFirst(RegExp(r'\.?0+$'), ''),
                          e.toAmount?.currency.code ?? '',
                        ),
                        style: TextStyle(fontFeatures: AppTypography.tabular),
                      ),
                    ),
                  if (e.note.isNotEmpty)
                    InfoTile(
                      icon: AppIcons.note,
                      label: l.note,
                      value: Text(e.note),
                    ),
                  if (e.tags.isNotEmpty)
                    InfoTile(
                      icon: AppIcons.tag,
                      label: l.tags,
                      value: Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: [
                          for (final t in e.tags)
                            Chip(
                              label: Text(t),
                              visualDensity: VisualDensity.compact,
                            ),
                        ],
                      ),
                    ),
                ],
              ),
              if (e.type == TransactionType.expense) _WarrantyLink(e.id),
              if (receipts.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.l),
                Section(
                  title: l.receipts,
                  child: ReceiptStrip(receipts: receipts),
                ),
              ],
              const SizedBox(height: AppSpacing.l),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.tonalIcon(
                      key: const Key('editEntry'),
                      onPressed: () => EntryEditor.open(context, editId: e.id),
                      icon: const Icon(AppIcons.edit, size: 18),
                      label: Text(l.edit),
                    ),
                  ),
                  // A balance correction isn't something to repeat.
                  if (e.type != TransactionType.adjustment) ...[
                    const SizedBox(width: AppSpacing.s),
                    Expanded(
                      child: OutlinedButton.icon(
                        key: const Key('duplicateEntry'),
                        onPressed: () => EntryEditor.duplicate(context, e.id),
                        icon: const Icon(AppIcons.duplicate, size: 18),
                        label: FittedBox(child: Text(l.duplicate)),
                      ),
                    ),
                  ],
                  const SizedBox(width: AppSpacing.xs),
                  IconButton(
                    key: const Key('deleteEntry'),
                    tooltip: l.delete,
                    color: c.danger,
                    onPressed: () => _delete(context),
                    icon: const Icon(AppIcons.delete),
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

/// "Warranty · Until 25 Dec 2027 · 1 year", opening the warranty; nothing
/// when the expense has none.
class _WarrantyLink extends StatelessWidget {
  const _WarrantyLink(this.entryId);

  final String entryId;

  @override
  Widget build(BuildContext context) => Watch<Warranty?>(
    () => getIt<WarrantiesRepository>().watchAll().map(
      (all) => all.where((w) => w.transactionId == entryId).firstOrNull,
    ),
    sourceKey: entryId,
    builder: (context, w) {
      if (w == null) return const SizedBox.shrink();
      final l = context.l10n;
      final length = w.lengthMonths;
      final until = l.warrantyUntil(context.warrantyDate(w.end));
      return Padding(
        padding: const EdgeInsets.only(top: AppSpacing.l),
        child: SurfaceCard(
          padding: EdgeInsets.zero,
          children: [
            InkWell(
              key: const Key('entryWarranty'),
              onTap: () => context.push(Routes.warranty(w.id)),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.l),
                child: Row(
                  children: [
                    Expanded(
                      child: InfoTile(
                        icon: AppIcons.warranty.filled,
                        label: l.warranty,
                        value: Text(
                          length == null
                              ? until
                              : '$until · ${context.warrantyLength(length)}',
                        ),
                      ),
                    ),
                    DirectionalIcon(
                      AppIcons.chevronRight,
                      size: 16,
                      color: context.colors.inkMuted,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

/// "Split across 2 categories": every part with its amount, this one
/// marked. Edit opens the whole split (DECISIONS #159).
class _SplitParts extends StatelessWidget {
  const _SplitParts(this.view);

  final EntryView view;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Section(
      key: const Key('splitParts'),
      title: context.l10n.splitAcross(view.splitCount),
      child: Watch<List<EntryView>>(
        () =>
            getIt<TransactionsRepository>().watchSplit(view.entry.splitGroup!),
        sourceKey: view.entry.splitGroup,
        builder: (context, parts) => SurfaceCard(
          children: [
            for (final p in parts ?? const <EntryView>[])
              Row(
                children: [
                  CategoryBadge(p.category, size: 32),
                  const SizedBox(width: AppSpacing.m),
                  Expanded(
                    child: Text(
                      context.categoryName(p.category),
                      style: context.text.titleSmall!.copyWith(
                        color: p.entry.id == view.entry.id ? c.ink : c.inkMuted,
                      ),
                    ),
                  ),
                  AmountText(p.entry.amount, style: context.text.titleSmall),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
