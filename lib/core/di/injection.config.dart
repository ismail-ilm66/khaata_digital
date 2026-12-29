// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:flutter_local_notifications/flutter_local_notifications.dart'
    as _i163;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:khaata_digital/core/app_refresh.dart' as _i825;
import 'package:khaata_digital/core/db/app_database.dart' as _i577;
import 'package:khaata_digital/core/di/database_module.dart' as _i503;
import 'package:khaata_digital/core/files/file_gateway.dart' as _i635;
import 'package:khaata_digital/core/telemetry/telemetry.dart' as _i943;
import 'package:khaata_digital/core/telemetry/usage_profile.dart' as _i41;
import 'package:khaata_digital/core/update/app_update.dart' as _i948;
import 'package:khaata_digital/features/accounts/data/accounts_repository_impl.dart'
    as _i546;
import 'package:khaata_digital/features/accounts/data/firestore_logo_switch.dart'
    as _i445;
import 'package:khaata_digital/features/accounts/domain/account.dart' as _i720;
import 'package:khaata_digital/features/accounts/domain/account_logos.dart'
    as _i50;
import 'package:khaata_digital/features/accounts/presentation/account_form_cubit.dart'
    as _i698;
import 'package:khaata_digital/features/accounts/presentation/accounts_bloc.dart'
    as _i693;
import 'package:khaata_digital/features/backup/data/auto_backup.dart' as _i746;
import 'package:khaata_digital/features/backup/data/backup_service.dart'
    as _i122;
import 'package:khaata_digital/features/backup/data/google_drive_store.dart'
    as _i1066;
import 'package:khaata_digital/features/backup/domain/cloud_backup_store.dart'
    as _i597;
import 'package:khaata_digital/features/backup/presentation/backup_bloc.dart'
    as _i102;
import 'package:khaata_digital/features/backup/presentation/backup_health.dart'
    as _i904;
import 'package:khaata_digital/features/backup/presentation/restore_bloc.dart'
    as _i262;
import 'package:khaata_digital/features/budgets/data/budgets_repository_impl.dart'
    as _i414;
import 'package:khaata_digital/features/budgets/domain/budget.dart' as _i608;
import 'package:khaata_digital/features/budgets/presentation/budgets_bloc.dart'
    as _i589;
import 'package:khaata_digital/features/categories/data/categories_repository_impl.dart'
    as _i787;
import 'package:khaata_digital/features/categories/domain/category.dart'
    as _i420;
import 'package:khaata_digital/features/categories/presentation/categories_cubit.dart'
    as _i276;
import 'package:khaata_digital/features/convert/data/account_person_converter.dart'
    as _i395;
import 'package:khaata_digital/features/feedback/data/firebase_inbox.dart'
    as _i420;
import 'package:khaata_digital/features/feedback/data/firestore_feedback.dart'
    as _i357;
import 'package:khaata_digital/features/feedback/domain/feedback.dart' as _i127;
import 'package:khaata_digital/features/feedback/domain/feedback_thread.dart'
    as _i160;
import 'package:khaata_digital/features/feedback/presentation/feedback_threads_cubit.dart'
    as _i239;
import 'package:khaata_digital/features/home/presentation/home_cubit.dart'
    as _i24;
import 'package:khaata_digital/features/import_export/data/export_service.dart'
    as _i644;
import 'package:khaata_digital/features/import_export/data/firestore_import_files.dart'
    as _i602;
import 'package:khaata_digital/features/import_export/data/firestore_import_issues.dart'
    as _i321;
import 'package:khaata_digital/features/import_export/data/import_service.dart'
    as _i511;
import 'package:khaata_digital/features/import_export/domain/exporter.dart'
    as _i1;
import 'package:khaata_digital/features/import_export/domain/import_issue.dart'
    as _i819;
import 'package:khaata_digital/features/import_export/presentation/import_bloc.dart'
    as _i178;
import 'package:khaata_digital/features/onboarding/data/app_start.dart'
    as _i397;
import 'package:khaata_digital/features/onboarding/presentation/onboarding_cubit.dart'
    as _i109;
import 'package:khaata_digital/features/people/data/people_repository_impl.dart'
    as _i733;
import 'package:khaata_digital/features/people/domain/person.dart' as _i260;
import 'package:khaata_digital/features/promo/data/firestore_promoted_apps.dart'
    as _i445;
import 'package:khaata_digital/features/promo/domain/promoted_app.dart'
    as _i416;
import 'package:khaata_digital/features/rating/data/rating_prompt.dart'
    as _i115;
import 'package:khaata_digital/features/recurring/data/recurring_repository_impl.dart'
    as _i1059;
import 'package:khaata_digital/features/recurring/data/reminders.dart' as _i985;
import 'package:khaata_digital/features/recurring/domain/recurring_rule.dart'
    as _i295;
import 'package:khaata_digital/features/reminders/data/daily_reminders.dart'
    as _i394;
import 'package:khaata_digital/features/reminders/presentation/daily_reminder_section.dart'
    as _i457;
import 'package:khaata_digital/features/reports/data/reports_repository_impl.dart'
    as _i423;
import 'package:khaata_digital/features/reports/domain/report.dart' as _i318;
import 'package:khaata_digital/features/reports/presentation/reports_bloc.dart'
    as _i556;
import 'package:khaata_digital/features/security/data/local_device_auth.dart'
    as _i36;
import 'package:khaata_digital/features/security/domain/device_auth.dart'
    as _i234;
import 'package:khaata_digital/features/security/presentation/lock_cubit.dart'
    as _i246;
import 'package:khaata_digital/features/settings/data/diagnostics.dart'
    as _i756;
import 'package:khaata_digital/features/settings/data/settings_repository_impl.dart'
    as _i744;
import 'package:khaata_digital/features/settings/domain/settings_repository.dart'
    as _i109;
import 'package:khaata_digital/features/settings/presentation/cubit/locale_cubit.dart'
    as _i310;
import 'package:khaata_digital/features/settings/presentation/cubit/preference_cubits.dart'
    as _i795;
import 'package:khaata_digital/features/settings/presentation/cubit/theme_cubit.dart'
    as _i547;
import 'package:khaata_digital/features/to_pay/data/to_pay_repository_impl.dart'
    as _i338;
import 'package:khaata_digital/features/to_pay/domain/planned_payment.dart'
    as _i617;
import 'package:khaata_digital/features/transactions/data/receipt_store.dart'
    as _i761;
import 'package:khaata_digital/features/transactions/data/transactions_repository_impl.dart'
    as _i724;
import 'package:khaata_digital/features/transactions/domain/transactions_repository.dart'
    as _i208;
import 'package:khaata_digital/features/transactions/presentation/form/transaction_form_bloc.dart'
    as _i595;
import 'package:khaata_digital/features/transactions/presentation/list/transaction_list_bloc.dart'
    as _i610;
import 'package:khaata_digital/features/warranties/data/warranties_repository_impl.dart'
    as _i797;
import 'package:khaata_digital/features/warranties/domain/warranty.dart'
    as _i465;

const String _test = 'test';
const String _prod = 'prod';

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final reminderModule = _$ReminderModule();
    final databaseModule = _$DatabaseModule();
    final receiptModule = _$ReceiptModule();
    gh.lazySingleton<_i904.BackupHealth>(() => _i904.BackupHealth());
    gh.lazySingleton<_i163.FlutterLocalNotificationsPlugin>(
      () => reminderModule.notifications,
    );
    gh.lazySingleton<_i416.PromotedApps>(
      () => _i445.FakePromotedApps(),
      registerFor: {_test},
    );
    gh.lazySingleton<_i943.Telemetry>(
      () => _i943.SilentTelemetry(),
      registerFor: {_test},
    );
    gh.lazySingleton<_i127.FeedbackInbox>(
      () => _i420.MemoryFeedbackInbox(),
      registerFor: {_test},
    );
    gh.lazySingleton<_i819.ImportFiles>(
      () => _i602.RecordingImportFiles(),
      registerFor: {_test},
    );
    gh.lazySingleton<_i160.FeedbackThreads>(
      () => _i357.FakeFeedbackThreads(),
      registerFor: {_test},
    );
    gh.lazySingleton<_i819.ImportIssues>(
      () => _i321.RecordingImportIssues(),
      registerFor: {_test},
    );
    gh.lazySingleton<_i127.FeedbackSender>(
      () => _i357.RecordingFeedback(),
      registerFor: {_test},
    );
    gh.lazySingleton<_i948.AppUpdate>(
      () => _i948.NoAppUpdate(),
      registerFor: {_test},
    );
    gh.lazySingleton<_i50.LogoSwitch>(
      () => _i445.FixedLogoSwitch(),
      registerFor: {_test},
    );
    gh.lazySingleton<_i115.AppStore>(
      () => _i115.FakeAppStore(),
      registerFor: {_test},
    );
    gh.lazySingleton<_i597.CloudBackupStore>(
      () => _i1066.GoogleDriveStore(),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i416.PromotedApps>(
      () => _i445.FirestorePromotedApps(),
      registerFor: {_prod},
    );
    gh.singleton<_i577.AppDatabase>(
      () => databaseModule.database,
      registerFor: {_prod},
      dispose: _i503.closeDatabase,
    );
    gh.lazySingleton<_i761.ReceiptStore>(
      () => receiptModule.receiptStore,
      registerFor: {_prod},
    );
    gh.lazySingleton<_i617.ToPayRepository>(
      () => _i338.ToPayRepositoryImpl(gh<_i577.AppDatabase>()),
    );
    gh.lazySingleton<_i122.BackupService>(
      () => _i122.BackupService(
        gh<_i577.AppDatabase>(),
        gh<_i761.ReceiptStore>(),
      ),
    );
    gh.lazySingleton<_i511.ImportService>(
      () => _i511.ImportService(gh<_i577.AppDatabase>()),
    );
    gh.lazySingleton<_i50.LogoSwitch>(
      () => _i445.FirestoreLogoSwitch(),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i234.DeviceAuth>(
      () => _i36.LocalDeviceAuth(),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i635.FileGateway>(
      () => _i635.SystemFileGateway(),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i160.FeedbackThreads>(
      () => _i357.FirestoreFeedbackThreads(),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i115.AppStore>(
      () => _i115.PlayStore(),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i720.AccountsRepository>(
      () => _i546.AccountsRepositoryImpl(gh<_i577.AppDatabase>()),
    );
    gh.lazySingleton<_i948.AppUpdate>(
      () => _i948.PlayAppUpdate(),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i943.Telemetry>(
      () => _i943.FirebaseTelemetry(),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i208.TransactionsRepository>(
      () => _i724.TransactionsRepositoryImpl(
        gh<_i577.AppDatabase>(),
        gh<_i761.ReceiptStore>(),
      ),
    );
    gh.lazySingleton<_i608.BudgetsRepository>(
      () => _i414.BudgetsRepositoryImpl(gh<_i577.AppDatabase>()),
    );
    gh.lazySingleton<_i318.ReportsRepository>(
      () => _i423.ReportsRepositoryImpl(gh<_i577.AppDatabase>()),
    );
    gh.lazySingleton<_i127.FeedbackInbox>(
      () => _i420.FirebaseFeedbackInbox(),
      registerFor: {_prod},
    );
    gh.factory<_i610.TransactionListBloc>(
      () => _i610.TransactionListBloc(gh<_i208.TransactionsRepository>()),
    );
    gh.lazySingleton<_i127.FeedbackSender>(
      () => _i357.FirestoreFeedback(),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i109.SettingsRepository>(
      () => _i744.SettingsRepositoryImpl(
        gh<_i577.AppDatabase>(),
        telemetry: gh<_i943.Telemetry>(),
      ),
    );
    gh.lazySingleton<_i795.HideBalanceCubit>(
      () => _i795.HideBalanceCubit(gh<_i109.SettingsRepository>()),
    );
    gh.lazySingleton<_i397.AppStart>(
      () => _i397.AppStart(
        gh<_i109.SettingsRepository>(),
        gh<_i577.AppDatabase>(),
      ),
    );
    gh.lazySingleton<_i756.Diagnostics>(
      () => _i756.Diagnostics(
        gh<_i122.BackupService>(),
        gh<_i904.BackupHealth>(),
        gh<_i577.AppDatabase>(),
        gh<_i943.Telemetry>(),
      ),
    );
    gh.factory<_i698.AccountFormCubit>(
      () => _i698.AccountFormCubit(
        gh<_i720.AccountsRepository>(),
        gh<_i761.ReceiptStore>(),
      ),
    );
    gh.lazySingleton<_i746.AutoBackup>(
      () => _i746.AutoBackup(
        gh<_i122.BackupService>(),
        gh<_i597.CloudBackupStore>(),
        gh<_i109.SettingsRepository>(),
      ),
    );
    gh.lazySingleton<_i115.RatingPrompt>(
      () => _i115.RatingPrompt(
        gh<_i577.AppDatabase>(),
        gh<_i109.SettingsRepository>(),
      ),
    );
    gh.factory<_i102.BackupBloc>(
      () => _i102.BackupBloc(
        gh<_i122.BackupService>(),
        gh<_i597.CloudBackupStore>(),
        gh<_i109.SettingsRepository>(),
        gh<_i635.FileGateway>(),
      ),
    );
    gh.lazySingleton<_i239.FeedbackThreadsCubit>(
      () => _i239.FeedbackThreadsCubit(
        gh<_i109.SettingsRepository>(),
        gh<_i160.FeedbackThreads>(),
        gh<_i943.Telemetry>(),
      ),
    );
    gh.lazySingleton<_i41.UsageProfile>(
      () => _i41.UsageProfile(
        gh<_i577.AppDatabase>(),
        gh<_i109.SettingsRepository>(),
        gh<_i943.Telemetry>(),
      ),
    );
    gh.lazySingleton<_i465.WarrantiesRepository>(
      () => _i797.WarrantiesRepositoryImpl(
        gh<_i577.AppDatabase>(),
        gh<_i761.ReceiptStore>(),
      ),
    );
    gh.lazySingleton<_i246.LockCubit>(
      () => _i246.LockCubit(
        gh<_i109.SettingsRepository>(),
        gh<_i234.DeviceAuth>(),
      ),
    );
    gh.lazySingleton<_i1.Exporter>(
      () => _i644.ExportService(
        gh<_i208.TransactionsRepository>(),
        gh<_i720.AccountsRepository>(),
      ),
    );
    gh.lazySingleton<_i420.CategoriesRepository>(
      () => _i787.CategoriesRepositoryImpl(gh<_i577.AppDatabase>()),
    );
    gh.lazySingleton<_i795.HapticsCubit>(
      () => _i795.HapticsCubit(gh<_i109.SettingsRepository>()),
    );
    gh.lazySingleton<_i795.BudgetCycleCubit>(
      () => _i795.BudgetCycleCubit(gh<_i109.SettingsRepository>()),
    );
    gh.lazySingleton<_i795.CurrencyCubit>(
      () => _i795.CurrencyCubit(gh<_i109.SettingsRepository>()),
    );
    gh.lazySingleton<_i795.CompactListsCubit>(
      () => _i795.CompactListsCubit(gh<_i109.SettingsRepository>()),
    );
    gh.lazySingleton<_i795.HomeCardStyleCubit>(
      () => _i795.HomeCardStyleCubit(gh<_i109.SettingsRepository>()),
    );
    gh.lazySingleton<_i795.CategoriesByUseCubit>(
      () => _i795.CategoriesByUseCubit(gh<_i109.SettingsRepository>()),
    );
    gh.lazySingleton<_i795.AccountsByUseCubit>(
      () => _i795.AccountsByUseCubit(gh<_i109.SettingsRepository>()),
    );
    gh.lazySingleton<_i795.NetWorthLoansCubit>(
      () => _i795.NetWorthLoansCubit(gh<_i109.SettingsRepository>()),
    );
    gh.lazySingleton<_i795.HomeAccountsGridCubit>(
      () => _i795.HomeAccountsGridCubit(gh<_i109.SettingsRepository>()),
    );
    gh.lazySingleton<_i795.HomeLayoutCubit>(
      () => _i795.HomeLayoutCubit(gh<_i109.SettingsRepository>()),
    );
    gh.lazySingleton<_i260.PeopleRepository>(
      () => _i733.PeopleRepositoryImpl(
        gh<_i577.AppDatabase>(),
        gh<_i208.TransactionsRepository>(),
      ),
    );
    gh.lazySingleton<_i310.LocaleCubit>(
      () => _i310.LocaleCubit(gh<_i109.SettingsRepository>()),
    );
    gh.lazySingleton<_i547.ThemeCubit>(
      () => _i547.ThemeCubit(gh<_i109.SettingsRepository>()),
    );
    gh.lazySingleton<_i295.RecurringRepository>(
      () => _i1059.RecurringRepositoryImpl(
        gh<_i577.AppDatabase>(),
        gh<_i208.TransactionsRepository>(),
      ),
    );
    gh.lazySingleton<_i295.ReminderScheduler>(
      () => reminderModule.reminders(
        gh<_i163.FlutterLocalNotificationsPlugin>(),
        gh<_i109.SettingsRepository>(),
      ),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i819.ImportFiles>(
      () => _i602.FirestoreImportFiles(gh<_i756.Diagnostics>()),
      registerFor: {_prod},
    );
    gh.factory<_i589.BudgetsBloc>(
      () => _i589.BudgetsBloc(
        gh<_i608.BudgetsRepository>(),
        gh<_i795.BudgetCycleCubit>(),
        gh<_i795.CurrencyCubit>(),
      ),
    );
    gh.lazySingleton<_i819.ImportIssues>(
      () => _i321.FirestoreImportIssues(
        gh<_i756.Diagnostics>(),
        gh<_i109.SettingsRepository>(),
      ),
      registerFor: {_prod},
    );
    gh.lazySingleton<_i394.DailyReminders>(
      () => _i394.DailyReminders(
        gh<_i577.AppDatabase>(),
        gh<_i109.SettingsRepository>(),
        gh<_i295.ReminderScheduler>(),
      ),
    );
    gh.factory<_i457.DailyReminderCubit>(
      () => _i457.DailyReminderCubit(gh<_i394.DailyReminders>()),
    );
    gh.factory<_i178.ImportBloc>(
      () => _i178.ImportBloc(
        gh<_i511.ImportService>(),
        gh<_i122.BackupService>(),
        gh<_i795.CurrencyCubit>(),
        gh<_i720.AccountsRepository>(),
        gh<_i819.ImportIssues>(),
        gh<_i819.ImportFiles>(),
      ),
    );
    gh.factory<_i395.AccountPersonConverter>(
      () => _i395.AccountPersonConverter(
        gh<_i577.AppDatabase>(),
        gh<_i720.AccountsRepository>(),
        gh<_i260.PeopleRepository>(),
        gh<_i295.RecurringRepository>(),
        gh<_i122.BackupService>(),
      ),
    );
    gh.factory<_i24.HomeCubit>(
      () => _i24.HomeCubit(
        gh<_i720.AccountsRepository>(),
        gh<_i208.TransactionsRepository>(),
        gh<_i608.BudgetsRepository>(),
        gh<_i260.PeopleRepository>(),
        gh<_i617.ToPayRepository>(),
        gh<_i318.ReportsRepository>(),
        gh<_i465.WarrantiesRepository>(),
        gh<_i295.RecurringRepository>(),
        gh<_i795.BudgetCycleCubit>(),
        gh<_i795.CurrencyCubit>(),
      ),
    );
    gh.factory<_i693.AccountsBloc>(
      () => _i693.AccountsBloc(
        gh<_i720.AccountsRepository>(),
        gh<_i260.PeopleRepository>(),
      ),
    );
    gh.factory<_i276.CategoriesCubit>(
      () => _i276.CategoriesCubit(gh<_i420.CategoriesRepository>()),
    );
    gh.lazySingleton<_i795.CountryCubit>(
      () => _i795.CountryCubit(
        gh<_i109.SettingsRepository>(),
        gh<_i795.CurrencyCubit>(),
      ),
    );
    gh.factory<_i556.ReportsBloc>(
      () => _i556.ReportsBloc(
        gh<_i318.ReportsRepository>(),
        gh<_i795.BudgetCycleCubit>(),
        gh<_i795.CurrencyCubit>(),
      ),
    );
    gh.lazySingleton<_i825.AppRefresh>(
      () => _i825.AppRefresh(
        gh<_i577.AppDatabase>(),
        gh<_i547.ThemeCubit>(),
        gh<_i310.LocaleCubit>(),
        gh<_i795.HideBalanceCubit>(),
        gh<_i795.BudgetCycleCubit>(),
        gh<_i795.CurrencyCubit>(),
        gh<_i795.HapticsCubit>(),
        gh<_i795.CountryCubit>(),
        gh<_i795.AccountsByUseCubit>(),
        gh<_i795.CategoriesByUseCubit>(),
        gh<_i795.NetWorthLoansCubit>(),
        gh<_i795.HomeAccountsGridCubit>(),
        gh<_i795.HomeLayoutCubit>(),
        gh<_i795.CompactListsCubit>(),
        gh<_i795.HomeCardStyleCubit>(),
        gh<_i295.RecurringRepository>(),
        gh<_i295.ReminderScheduler>(),
      ),
    );
    gh.factory<_i109.OnboardingCubit>(
      () => _i109.OnboardingCubit(
        gh<_i795.CurrencyCubit>(),
        gh<_i795.BudgetCycleCubit>(),
        gh<_i720.AccountsRepository>(),
        gh<_i397.AppStart>(),
      ),
    );
    gh.factory<_i595.TransactionFormBloc>(
      () => _i595.TransactionFormBloc(
        gh<_i208.TransactionsRepository>(),
        gh<_i720.AccountsRepository>(),
        gh<_i420.CategoriesRepository>(),
        gh<_i109.SettingsRepository>(),
        gh<_i260.PeopleRepository>(),
        gh<_i295.RecurringRepository>(),
        gh<_i295.ReminderScheduler>(),
        gh<_i617.ToPayRepository>(),
        gh<_i465.WarrantiesRepository>(),
      ),
    );
    gh.factory<_i262.RestoreBloc>(
      () => _i262.RestoreBloc(
        gh<_i122.BackupService>(),
        gh<_i825.AppRefresh>(),
        gh<_i904.BackupHealth>(),
      ),
    );
    return this;
  }
}

class _$ReminderModule extends _i985.ReminderModule {}

class _$DatabaseModule extends _i503.DatabaseModule {}

class _$ReceiptModule extends _i761.ReceiptModule {}
