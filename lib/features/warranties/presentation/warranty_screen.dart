import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/dates/calendar_day.dart';
import '../../../core/di/injection.dart';
import '../../../core/error/app_failure.dart';
import '../../../core/money/money_format.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/context_x.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/fit_end.dart';
import '../../../core/widgets/page_scaffold.dart';
import '../../../core/widgets/section.dart';
import '../../../core/widgets/surface_card.dart';
import '../../../core/widgets/tinted_badge.dart';
import '../../../core/widgets/watch.dart';
import '../../transactions/presentation/widgets/receipts.dart';
import '../domain/warranty.dart';
import 'warranty_sheet.dart';
import 'warranty_widgets.dart';

/// One warranty: when it ends, how long it runs, the slip and card (or the
/// expense's receipts), with Edit and Delete.
class WarrantyScreen extends StatelessWidget {
  const WarrantyScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    // Wrapped so "not loaded yet" (null) and "gone" (`w` null) differ.
    return Watch<({Warranty? w})>(
      () => getIt<WarrantiesRepository>().watchOne(id).map((w) => (w: w)),
      sourceKey: id,
      builder: (context, loaded) {
        final w = loaded?.w;
        if (w == null) {
          if (loaded != null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (context.mounted) Navigator.maybePop(context);
            });
          }
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return _Detail(w);
      },
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail(this.w);

  final Warranty w;

  Future<void> _edit(BuildContext context) async {
    final l = context.l10n;
    final draft = await showWarrantySheet(context, existing: w);
    if (draft == null || !context.mounted) return;
    try {
      await getIt<WarrantiesRepository>().update(w.id, draft);
    } on StorageFailure {
      if (context.mounted) showToast(context, l.receiptFailed);
      return;
    }
    if (context.mounted) showToast(context, l.saved);
  }

  Future<void> _delete(BuildContext context) async {
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final sure = await confirmSheet(
      context,
      title: l.deleteWarrantyTitle,
      message: w.isLinked ? l.deleteLinkedWarrantyBody : l.deleteWarrantyBody,
      confirmLabel: l.delete,
    );
    if (!sure || !context.mounted) return;
    Navigator.pop(context);
    await getIt<WarrantiesRepository>().remove(w.id);
    messenger.toast(l.warrantyDeleted);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final today = CalendarDay.of(DateTime.now());
    final span = w.start.daysUntil(w.end);
    final used = span <= 0
        ? 1.0
        : (w.start.daysUntil(today) / span).clamp(0.0, 1.0);
    final receipts = [for (final p in w.photos) ReceiptRef.stored(p)];
    final length = w.lengthMonths;

    return PageScaffold(
      title: w.item,
      subtitle: w.shop,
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
                      TintedBadge(icon: AppIcons.warranty.filled, size: 56),
                      const SizedBox(height: AppSpacing.m),
                      ShrinkToFit(
                        child: Text(
                          context.warrantyEnds(w, today),
                          key: const Key('warrantyEnds'),
                          style: context.text.titleLarge,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.s),
                      WarrantyPill(warranty: w, today: today),
                      const SizedBox(height: AppSpacing.l),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(AppRadii.s),
                        child: LinearProgressIndicator(
                          value: used,
                          minHeight: 6,
                          backgroundColor: c.surfaceMuted,
                          color: c.brand,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.l),
              SurfaceCard(
                children: [
                  InfoTile(
                    icon: AppIcons.calendar,
                    label: l.warrantyBoughtOn,
                    value: Text(context.warrantyDate(w.start)),
                  ),
                  InfoTile(
                    icon: AppIcons.warranty.regular,
                    label: l.warrantyLength,
                    value: Text(
                      length == null
                          ? l.warrantyUntil(context.warrantyDate(w.end))
                          : context.warrantyLength(length),
                    ),
                  ),
                  if (w.price case final price?)
                    InfoTile(
                      icon: AppIcons.toPay.regular,
                      label: l.amountLabel,
                      value: Text(const MoneyFormat().format(price)),
                    ),
                  if (w.transactionId case final tx?)
                    InkWell(
                      key: const Key('warrantyExpense'),
                      borderRadius: BorderRadius.circular(AppRadii.s),
                      onTap: () => context.push(Routes.entry(tx)),
                      child: Row(
                        children: [
                          Expanded(
                            child: InfoTile(
                              icon: AppIcons.receipt,
                              label: l.typeExpense,
                              value: Text(context.warrantyDate(w.start)),
                            ),
                          ),
                          DirectionalIcon(
                            AppIcons.chevronRight,
                            size: 16,
                            color: c.inkMuted,
                          ),
                        ],
                      ),
                    ),
                  if (w.note.isNotEmpty)
                    InfoTile(
                      icon: AppIcons.note,
                      label: l.note,
                      value: Text(w.note),
                    ),
                ],
              ),
              if (receipts.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.l),
                Section(
                  title: w.isLinked ? l.receipts : l.warrantyPhotos,
                  child: ReceiptStrip(receipts: receipts),
                ),
              ],
              const SizedBox(height: AppSpacing.l),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.tonalIcon(
                      key: const Key('editWarranty'),
                      onPressed: () => _edit(context),
                      icon: const Icon(AppIcons.edit, size: 18),
                      label: Text(l.edit),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.m),
                  FitEnd(
                    fraction: 0.4,
                    child: TextButton.icon(
                      key: const Key('deleteWarranty'),
                      style: TextButton.styleFrom(foregroundColor: c.danger),
                      onPressed: () => _delete(context),
                      icon: const Icon(AppIcons.delete, size: 18),
                      label: Text(l.delete),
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
