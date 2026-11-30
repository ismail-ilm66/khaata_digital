import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../core/di/injection.dart';
import '../../../core/telemetry/telemetry.dart';
import '../../../core/theme/context_x.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/app_switch.dart';
import '../../../core/widgets/section.dart';
import '../../../core/widgets/surface_card.dart';
import '../data/daily_reminders.dart';
import '../domain/nudges.dart';

/// Settings → Reminders: the reminder to add spending, on or off, and its
/// time, learned or picked (DECISIONS #165). When the phone blocks the
/// app's notifications, it says so and offers to fix it.
class DailyReminderSection extends StatelessWidget {
  const DailyReminderSection({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<DailyReminderCubit>(),
    child: const _Section(),
  );
}

class _Section extends StatefulWidget {
  const _Section();

  @override
  State<_Section> createState() => _SectionState();
}

class _SectionState extends State<_Section> {
  /// Back from the phone's settings: read the permission again.
  late final _lifecycle = AppLifecycleListener(
    onResume: () => context.read<DailyReminderCubit>().load(),
  );

  @override
  void initState() {
    super.initState();
    _lifecycle;
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<DailyReminderCubit, DailyReminderSettings?>(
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
              if (on && s != null && !s.allowed)
                SettingTile(
                  key: const Key('notificationsOff'),
                  icon: AppIcons.warning,
                  title: l10n.notificationsOff,
                  subtitle: l10n.notificationsOffHint,
                  trailing: Text(
                    l10n.allow,
                    style: context.text.titleSmall!.copyWith(
                      color: context.colors.danger,
                    ),
                  ),
                  onTap: cubit.allow,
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
    if (s != null) {
      emit((on: on, fixed: s.fixed, learned: s.learned, allowed: s.allowed));
    }
    await _reminders.setOn(on);
    await load();
  }

  /// "Notifications are off": ask again, or open the phone's settings.
  Future<void> allow() async {
    final granted = await _reminders.allowNotifications();
    getIt<Telemetry>().event('notification_permission', {
      'granted': granted ? 'yes' : 'no',
      'where': 'settings',
    });
    await load();
  }

  Future<void> setTime(int? minute) async {
    await _reminders.setTime(minute);
    await load();
  }
}
