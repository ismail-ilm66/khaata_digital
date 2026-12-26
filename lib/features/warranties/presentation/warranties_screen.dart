import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/dates/calendar_day.dart';
import '../../../core/di/injection.dart';
import '../../../core/error/app_failure.dart';
import '../../../core/feedback/haptics.dart';
import '../../../core/router/routes.dart';
import '../../../core/telemetry/telemetry.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/context_x.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/feedback.dart';
import '../../../core/widgets/page_scaffold.dart';
import '../../../core/widgets/section.dart';
import '../../../core/widgets/surface_card.dart';
import '../../../core/widgets/watch.dart';
import '../../recurring/domain/recurring_rule.dart';
import '../domain/warranty.dart';
import 'warranty_sheet.dart';
import 'warranty_widgets.dart';

/// More → Warranties: what's still covered and until when, ending soon
/// first, each with its slip (DECISIONS #202).
class WarrantiesScreen extends StatelessWidget {
  const WarrantiesScreen({super.key});

  /// Adds one on its own: something bought before Kharcha.
  static Future<void> add(BuildContext context) async {
    final l = context.l10n;
    final draft = await showWarrantySheet(context);
    if (draft == null || !context.mounted) return;
    try {
      await getIt<WarrantiesRepository>().add(draft);
    } on StorageFailure {
      if (context.mounted) showToast(context, l.receiptFailed);
      return;
    }
    getIt<Telemetry>().event('warranty_added', {'source': 'standalone'});
    await Haptics.success();
    if (context.mounted) showToast(context, l.saved);
    await getIt<ReminderScheduler>().requestPermission();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Watch<List<Warranty>>(
      getIt<WarrantiesRepository>().watchAll,
      builder: (context, all) {
        final today = CalendarDay.of(DateTime.now());
        final groups = WarrantyGroups.of(all ?? const [], today);
        Widget group(String key, String title, List<Warranty> items) => Section(
          key: Key(key),
          title: title,
          child: SurfaceCard(
            padding: EdgeInsets.zero,
            children: [
              for (final w in items)
                WarrantyTile(
                  warranty: w,
                  today: today,
                  onTap: () => context.push(Routes.warranty(w.id)),
                ),
            ],
          ),
        );
        return PageScaffold(
          title: l.warranties,
          trailing: HeaderButton(
            key: const Key('addWarranty'),
            primary: true,
            icon: AppIcons.plus,
            tooltip: l.addWarranty,
            onPressed: () => add(context),
          ),
          slivers: [
            if (all == null)
              const SliverToBoxAdapter(child: SizedBox.shrink())
            else if (groups.isEmpty)
              SliverToBoxAdapter(
                child: EmptyState(
                  icon: AppIcons.warranty.filled,
                  title: l.warrantiesEmptyTitle,
                  message: l.warrantiesEmptyBody,
                  action: FilledButton(
                    key: const Key('addFirstWarranty'),
                    onPressed: () => add(context),
                    child: Text(l.addWarranty),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.page,
                ),
                sliver: SliverList.list(
                  children: [
                    if (groups.endingSoon.isNotEmpty)
                      group(
                        'warrantiesEndingSoon',
                        l.warrantyEndingSoon,
                        groups.endingSoon,
                      ),
                    if (groups.active.isNotEmpty)
                      group(
                        'warrantiesActive',
                        l.warrantyActive,
                        groups.active,
                      ),
                    if (groups.ended.isNotEmpty)
                      group('warrantiesEnded', l.warrantyEnded, groups.ended),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}
