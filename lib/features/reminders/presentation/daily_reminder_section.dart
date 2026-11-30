import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../core/di/injection.dart';
import '../../../core/theme/context_x.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/app_switch.dart';
import '../../../core/widgets/section.dart';
import '../../../core/widgets/surface_card.dart';
import '../data/daily_reminders.dart';
import '../domain/nudges.dart';

/// Settings → Reminders: the reminder to add spending, on or off, and its
/// time, learned or picked (DECISIONS #165).
class DailyReminderSection extends StatelessWidget {
  const DailyReminderSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocProvider(
      create: (_) => getIt<DailyReminderCubit>(),
      child: BlocBuilder<DailyReminderCubit, DailyReminderSettings?>(
        builder: (context, s) {
          final cubit = context.read<DailyReminderCubit>();
          final on = s?.on ?? true;
          return Section(
            title: l10n.remindersSection,
            child: SurfaceCard(
              children: [
                SettingTile(
                  key: const Key('dailyReminderTile'),
                  icon: AppIcons.reminder.filled,
                  title: l10n.dailyReminder,
                  subtitle: l10n.dailyReminderHint,
                  trailing: AppSwitch(value: on, onChanged: cubit.setOn),
                ),
                if (on && s != null)
                  SettingTile(
                    key: const Key('dailyReminderTimeTile'),
                    icon: AppIcons.clock,
                    title: l10n.dailyReminderTime,
                    subtitle: s.fixed == null
                        ? l10n.dailyReminderTimeLearned
                        : l10n.dailyReminderTimeFixed,
                    trailing: Text(
                      _time(context, s.fixed ?? s.learned ?? defaultMinute),
                      style: context.text.titleSmall,
                    ),
                    onTap: () => _pickTime(context, s),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  static String _time(BuildContext context, int minute) =>
      MaterialLocalizations.of(
        context,
      ).formatTimeOfDay(TimeOfDay(hour: minute ~/ 60, minute: minute % 60));

  Future<void> _pickTime(BuildContext context, DailyReminderSettings s) async {
    final l10n = context.l10n;
    final cubit = context.read<DailyReminderCubit>();
    final auto = s.learned == null
        ? l10n.dailyReminderAutomaticDefault(_time(context, defaultMinute))
        : l10n.dailyReminderAutomaticLearned(_time(context, s.learned!));
    final choice = await pickOne<bool>(
      context,
      searchable: false,
      title: l10n.dailyReminderTimeTitle,
      selected: s.fixed == null,
      items: [
        PickItem(
          value: true,
          title: l10n.dailyReminderAutomatic,
          subtitle: auto,
        ),
        PickItem(
          value: false,
          title: l10n.dailyReminderPick,
          subtitle: l10n.dailyReminderTimeFixed,
        ),
      ],
    );
    if (choice == null || !context.mounted) return;
    if (choice) return cubit.setTime(null);
    final start = s.fixed ?? s.learned ?? defaultMinute;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: start ~/ 60, minute: start % 60),
    );
    if (picked != null) await cubit.setTime(picked.hour * 60 + picked.minute);
  }
}

/// The section's state; null while loading.
@injectable
class DailyReminderCubit extends Cubit<DailyReminderSettings?> {
  DailyReminderCubit(this._reminders) : super(null) {
    load();
  }

  final DailyReminders _reminders;

  Future<void> load() async {
    final s = await _reminders.settings();
    if (!isClosed) emit(s);
  }

  Future<void> setOn(bool on) async {
    final s = state;
    if (s != null) emit((on: on, fixed: s.fixed, learned: s.learned));
    await _reminders.setOn(on);
    await load();
  }

  Future<void> setTime(int? minute) async {
    await _reminders.setTime(minute);
    await load();
  }
}
