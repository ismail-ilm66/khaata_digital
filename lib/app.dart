import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';

import 'bootstrap.dart';
import 'core/di/injection.dart';
import 'core/l10n/gen/app_localizations.dart';
import 'core/router/app_router.dart';
import 'core/telemetry/telemetry.dart';
import 'core/theme/app_theme.dart';
import 'core/update/update_gate.dart';
import 'core/widgets/splash_handoff.dart';
import 'features/settings/presentation/cubit/locale_cubit.dart';
import 'features/settings/presentation/cubit/preference_cubits.dart';
import 'features/settings/presentation/cubit/theme_cubit.dart';
import 'features/security/presentation/lock_cubit.dart';
import 'features/security/presentation/lock_gate.dart';
import 'core/router/routes.dart';
import 'features/onboarding/data/app_start.dart';
import 'features/recurring/domain/recurring_rule.dart';
import 'features/reminders/data/daily_reminders.dart';
import 'features/transactions/presentation/form/entry_editor_screen.dart';
import 'features/to_pay/domain/planned_payment.dart';
import 'features/warranties/domain/warranty.dart';
import 'core/telemetry/usage_profile.dart';
import 'features/feedback/presentation/feedback_threads_cubit.dart';
import 'features/accounts/domain/account_logos.dart';

class KharchaApp extends StatefulWidget {
  const KharchaApp({super.key});

  @override
  State<KharchaApp> createState() => _KharchaAppState();
}

class _KharchaAppState extends State<KharchaApp> {
  final GoRouter _router = createRouter(
    initialLocation: getIt<AppStart>().showWelcome
        ? Routes.welcome
        : Routes.home,
  );

  /// Recurring entries due while the app sat in the background appear as
  /// soon as it comes back (iOS has no background job).
  late final AppLifecycleListener _lifecycle;

  /// "Hide balances" on: a balance shown with the eye hides again when
  /// the app locks.
  late final StreamSubscription<AppLockState> _relock;

  /// To pay reminders follow the list: any change (add, edit, paid,
  /// deleted, a restore) re-schedules them.
  late final StreamSubscription<void> _toPayReminders;

  /// Warranty reminders follow the warranties the same way.
  late final StreamSubscription<void> _warrantyReminders;

  /// Reminders to add spending follow the entries.
  late final StreamSubscription<void> _dailyReminders;

  /// A tapped reminder opens its list (a reminder to add spending: Add).
  late final StreamSubscription<ReminderTap> _reminderTaps;

  @override
  void initState() {
    super.initState();
    _relock = getIt<LockCubit>().stream
        .where((s) => s.locked)
        .listen((_) => getIt<HideBalanceCubit>().relocked());
    _router.routerDelegate.addListener(_reportScreen);
    // Who's using the app, for Analytics (DECISIONS #196).
    unawaited(getIt<UsageProfile>().refresh());
    // Replies to what the user sent (#197).
    unawaited(getIt<FeedbackThreadsCubit>().load());
    // Bank logos taken down from the server, if any (#199).
    getIt<LogoSwitch>().start();
    final reminders = getIt<ReminderScheduler>();
    _toPayReminders = getIt<ToPayRepository>()
        .watchOpen()
        .asyncMap((open) async {
          try {
            await reminders.syncToPay(open);
          } catch (e) {
            // Notifications are best-effort; the list still shows what's due.
            debugPrint('Kharcha: To pay reminder sync failed: $e');
          }
        })
        .listen(null);
    _warrantyReminders = getIt<WarrantiesRepository>()
        .watchAll()
        .asyncMap((all) async {
          try {
            await reminders.syncWarranties(all);
          } catch (e) {
            debugPrint('Kharcha: warranty reminder sync failed: $e');
          }
        })
        .listen(null);
    _reminderTaps = reminders.opened.listen((tap) {
      getIt<Telemetry>().event('reminder_opened', {
        'kind': tap.kind.name,
        if (tap.nudge case final n?) 'nudge': n.name,
      });
      switch (tap.kind) {
        case ReminderKind.toPay:
          _router.push(Routes.toPay);
        case ReminderKind.reply:
          _router.push(Routes.messages);
        case ReminderKind.recurring:
          _router.push(Routes.recurring);
        case ReminderKind.warranty:
          _router.push(
            tap.id == null ? Routes.warranties : Routes.warranty(tap.id!),
          );
        // Saved from here, the entry reports it came from a reminder.
        case ReminderKind.nudge:
          _router.push(
            Routes.addEntry,
            extra: const EntryEditorArgs(fromReminder: true),
          );
      }
    });
    _dailyReminders = getIt<DailyReminders>().follow();
    _lifecycle = AppLifecycleListener(
      onResume: () {
        catchUpRecurring();
        unawaited(getIt<UsageProfile>().refresh());
        unawaited(getIt<FeedbackThreadsCubit>().refresh());
        runAutoBackup();
        getIt<DailyReminders>().sync();
      },
    );
  }

  /// The screen now showing, by its route template ("/person/:id"), so no
  /// id ever leaves the phone.
  String? _screen;

  void _reportScreen() {
    final config = _router.routerDelegate.currentConfiguration;
    if (config.isEmpty) return;
    // A pushed page carries its own matches; the tabs are the base list.
    final last = config.last;
    final path = last is ImperativeRouteMatch
        ? last.matches.fullPath
        : config.fullPath;
    if (path == _screen) return;
    _screen = path;
    getIt<Telemetry>().screen(path);
  }

  @override
  void dispose() {
    _relock.cancel();
    _toPayReminders.cancel();
    _warrantyReminders.cancel();
    _reminderTaps.cancel();
    _dailyReminders.cancel();
    _lifecycle.dispose();
    _router.routerDelegate.removeListener(_reportScreen);
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: getIt<ThemeCubit>()),
        BlocProvider.value(value: getIt<LocaleCubit>()),
        BlocProvider.value(value: getIt<HideBalanceCubit>()),
        BlocProvider.value(value: getIt<BudgetCycleCubit>()),
        BlocProvider.value(value: getIt<CurrencyCubit>()),
        BlocProvider.value(value: getIt<CountryCubit>()),
        BlocProvider.value(value: getIt<AccountsByUseCubit>()),
        BlocProvider.value(value: getIt<CategoriesByUseCubit>()),
        BlocProvider.value(value: getIt<CompactListsCubit>()),
        BlocProvider.value(value: getIt<HomeCardStyleCubit>()),
        BlocProvider.value(value: getIt<NetWorthLoansCubit>()),
        BlocProvider.value(value: getIt<HomeAccountsGridCubit>()),
        BlocProvider.value(value: getIt<HomeLayoutCubit>()),
        BlocProvider.value(value: getIt<FeedbackThreadsCubit>()),
      ],
      child: Builder(
        builder: (context) {
          final themeMode = context.watch<ThemeCubit>().state;
          final locale = context.watch<LocaleCubit>().state;
          return MaterialApp.router(
            onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: themeMode,
            locale: locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            routerConfig: _router,
            // The update gate sits outside the splash, whose tree changes
            // when it finishes, so it keeps its state (one check a run).
            builder: (context, child) => UpdateGate(
              child: SplashHandoff(child: LockGate(child: child!)),
            ),
          );
        },
      ),
    );
  }
}
