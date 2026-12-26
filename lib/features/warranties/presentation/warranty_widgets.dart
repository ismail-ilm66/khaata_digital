import 'package:flutter/material.dart';

import '../../../core/dates/calendar_day.dart';
import '../../../core/l10n/date_labels.dart';
import '../../../core/money/money_format.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/context_x.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/fit_end.dart';
import '../../../core/widgets/tinted_badge.dart';
import '../../transactions/presentation/widgets/receipts.dart';
import '../domain/warranty.dart';

/// Warranty wording shared by the list, the detail and the forms.
extension WarrantyLabels on BuildContext {
  /// "6 months", "1 year", "1 year 6 months".
  String warrantyLength(int months) {
    final (:years, months: rest) = splitMonths(months);
    if (years == 0) return l10n.warrantyMonths(rest);
    if (rest == 0) return l10n.warrantyYears(years);
    return '${l10n.warrantyYears(years)} ${l10n.warrantyMonths(rest)}';
  }

  /// "25 Dec 2027".
  String warrantyDate(CalendarDay day) => fullDate(day.toLocal());

  /// What the pill says: days left when ending soon, the time left while
  /// active, "Ended" after.
  String warrantyPill(Warranty w, CalendarDay today) =>
      switch (w.statusOn(today)) {
        WarrantyStatus.endingSoon =>
          w.daysLeft(today) == 0
              ? l10n.warrantyEndsToday
              : l10n.warrantyDaysLeft(w.daysLeft(today)),
        WarrantyStatus.active => warrantyLength(w.monthsLeft(today)),
        WarrantyStatus.ended => l10n.warrantyEnded,
      };

  /// "Ends 25 Dec 2027" or "Ended 3 Mar 2024".
  String warrantyEnds(Warranty w, CalendarDay today) =>
      w.statusOn(today) == WarrantyStatus.ended
      ? l10n.warrantyEndedOn(warrantyDate(w.end))
      : l10n.warrantyEnds(warrantyDate(w.end));
}

/// The status pill: amber while ending soon, brand while active, quiet
/// once ended.
class WarrantyPill extends StatelessWidget {
  const WarrantyPill({super.key, required this.warranty, required this.today});

  final Warranty warranty;
  final CalendarDay today;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = switch (warranty.statusOn(today)) {
      WarrantyStatus.endingSoon => c.warning,
      WarrantyStatus.active => c.brand,
      WarrantyStatus.ended => c.inkMuted,
    };
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadii.l),
      ),
      child: Text(
        context.warrantyPill(warranty, today),
        maxLines: 1,
        style: context.text.labelMedium!.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// The first photo (the slip or a receipt), or a shield when there's none.
class WarrantyThumb extends StatelessWidget {
  const WarrantyThumb(this.warranty, {super.key, this.size = 44});

  final Warranty warranty;
  final double size;

  @override
  Widget build(BuildContext context) {
    final photo = warranty.photos.firstOrNull;
    if (photo == null) {
      return TintedBadge(icon: AppIcons.warranty.filled, size: size);
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadii.s),
      child: SizedBox.square(
        dimension: size,
        child: ReceiptImage(ReceiptRef.stored(photo)),
      ),
    );
  }
}

/// One warranty in the list: photo, item, when it ends (and its price),
/// and the status pill.
class WarrantyTile extends StatelessWidget {
  const WarrantyTile({
    super.key,
    required this.warranty,
    required this.today,
    required this.onTap,
  });

  final Warranty warranty;
  final CalendarDay today;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final w = warranty;
    final ended = w.statusOn(today) == WarrantyStatus.ended;
    final subtitle = [
      context.warrantyEnds(w, today),
      if (w.price case final price?) const MoneyFormat().format(price),
    ].join(' · ');
    return InkWell(
      key: Key('warranty-${w.item}'),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.l,
          vertical: AppSpacing.m,
        ),
        child: Row(
          children: [
            Opacity(opacity: ended ? 0.6 : 1, child: WarrantyThumb(w)),
            const SizedBox(width: AppSpacing.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    w.item,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleSmall!.copyWith(
                      color: ended ? context.colors.inkMuted : null,
                    ),
                  ),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.s),
            FitEnd(
              fraction: 0.35,
              child: WarrantyPill(warranty: w, today: today),
            ),
          ],
        ),
      ),
    );
  }
}
