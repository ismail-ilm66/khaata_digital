import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/dates/budget_cycle.dart';
import '../../../../core/feedback/haptics.dart';
import '../../../../core/money/currency.dart';
import '../../../../core/region/country.dart';
import '../../../home/domain/home_card_style.dart';
import '../../../home/domain/home_layout.dart';
import '../../domain/setting_key.dart';
import '../../domain/settings_repository.dart';
import 'setting_cubit.dart';

/// Whether balances show as dots right now, and the saved choice.
@immutable
class BalancePrivacy {
  const BalancePrivacy({required this.masked, required this.always});

  /// Hidden on screen at this moment.
  final bool masked;

  /// More → "Hide balances": every start (and every re-lock) begins hidden.
  final bool always;

  @override
  bool operator ==(Object other) =>
      other is BalancePrivacy &&
      other.masked == masked &&
      other.always == always;

  @override
  int get hashCode => Object.hash(masked, always);
}

/// Hides balances behind dots. The setting is saved; the eye on Home only
/// shows or hides them for this session, so a quick peek never turns the
/// setting off.
@lazySingleton
class HideBalanceCubit extends Cubit<BalancePrivacy> {
  HideBalanceCubit(this._settings)
    : super(const BalancePrivacy(masked: false, always: false));

  final SettingsRepository _settings;

  /// Loads the saved choice; call once at startup.
  Future<void> load() async {
    final always = await _settings.read(SettingKey.hideBalance) == 'true';
    emit(BalancePrivacy(masked: always, always: always));
  }

  /// The eye: this session only.
  void show() => emit(BalancePrivacy(masked: false, always: state.always));
  void hide() => emit(BalancePrivacy(masked: true, always: state.always));

  /// The setting: saved, and applied at once.
  Future<void> setAlways(bool on) async {
    emit(BalancePrivacy(masked: on, always: on));
    await _settings.write(SettingKey.hideBalance, '$on');
  }

  /// The app locked again: back to hidden if that's the setting.
  void relocked() {
    if (state.always) hide();
  }
}

/// Haptic feedback on or off; keeps [Haptics.enabled] in step.
@lazySingleton
class HapticsCubit extends SettingCubit<bool> {
  HapticsCubit(SettingsRepository r) : super(r, SettingKey.haptics, true) {
    stream.listen((on) => Haptics.enabled = on);
  }

  @override
  bool decode(String stored) => stored != 'false';

  @override
  String encode(bool value) => '$value';
}

/// The budget cycle built from the "month starts on…" setting.
@lazySingleton
class BudgetCycleCubit extends SettingCubit<BudgetCycle> {
  BudgetCycleCubit(SettingsRepository r)
    : super(r, SettingKey.monthStartDay, const BudgetCycle.calendar());

  @override
  BudgetCycle decode(String stored) => BudgetCycle.fromStorage(stored);

  @override
  String encode(BudgetCycle value) => value.toStorage();
}

/// The home currency used for summaries.
@lazySingleton
class CurrencyCubit extends SettingCubit<Currency> {
  CurrencyCubit(SettingsRepository r)
    : super(r, SettingKey.currencyCode, Currency.pkr);

  @override
  Currency decode(String stored) => Currency.of(stored);

  @override
  String encode(Currency value) => value.code;
}

/// Which country's banks and wallets the add-account picker offers. Until
/// the user picks one, it follows the phone (see [Countries.detect]).
@lazySingleton
class CountryCubit extends SettingCubit<Country> {
  CountryCubit(SettingsRepository r, this._currency)
    : super(r, SettingKey.country, Countries.pakistan);

  final CurrencyCubit _currency;

  /// The phone's region and time zone; tests replace them.
  @visibleForTesting
  static String? Function() deviceCountry = () =>
      PlatformDispatcher.instance.locale.countryCode;
  @visibleForTesting
  static int Function() utcOffsetMinutes = () =>
      DateTime.now().timeZoneOffset.inMinutes;

  @override
  Country decode(String stored) =>
      Countries.byCode(stored) ??
      Countries.detect(
        deviceCountry: deviceCountry(),
        utcOffsetMinutes: utcOffsetMinutes(),
        currencyCode: _currency.state.code,
      );

  @override
  String encode(Country value) => value.code;
}

/// Categories when adding an entry and on the Categories screen:
/// most-used first, or the user's own drag order (#211).
@lazySingleton
class CategoriesByUseCubit extends SettingCubit<bool> {
  CategoriesByUseCubit(SettingsRepository r)
    : super(r, SettingKey.categoriesByUse, true);

  @override
  bool decode(String stored) => stored != 'false';

  @override
  String encode(bool value) => '$value';
}

/// Entry rows a size smaller, so more fit on screen (#216).
@lazySingleton
class CompactListsCubit extends SettingCubit<bool> {
  CompactListsCubit(SettingsRepository r)
    : super(r, SettingKey.compactLists, false);

  @override
  bool decode(String stored) => stored == 'true';

  @override
  String encode(bool value) => '$value';
}

/// Home's summary card: today's green or the deep green (#226).
@lazySingleton
class HomeCardStyleCubit extends SettingCubit<HomeCardStyle> {
  HomeCardStyleCubit(SettingsRepository r)
    : super(r, SettingKey.homeCardStyle, HomeCardStyle.green);

  @override
  HomeCardStyle decode(String stored) => HomeCardStyle.decode(stored);

  @override
  String encode(HomeCardStyle value) => value.name;
}

/// Accounts on Home and the Accounts screen: most-used first, or the
/// user's own drag order.
@lazySingleton
class AccountsByUseCubit extends SettingCubit<bool> {
  AccountsByUseCubit(SettingsRepository r)
    : super(r, SettingKey.accountsByUse, true);

  @override
  bool decode(String stored) => stored != 'false';

  @override
  String encode(bool value) => '$value';
}

/// Whether net worth counts loans (DECISIONS #185): off by default; the
/// switch is under the total on the Accounts screen.
@lazySingleton
class NetWorthLoansCubit extends SettingCubit<bool> {
  NetWorthLoansCubit(SettingsRepository r)
    : super(r, SettingKey.netWorthLoans, false);

  /// Off unless turned on (owner, before release: #185).
  @override
  bool decode(String stored) => stored == 'true';

  @override
  String encode(bool value) => '$value';
}

/// Home's accounts as a grid rather than a scrolling row (DECISIONS #194):
/// a row by default, so Recent stays in view; the button by Accounts on
/// Home switches, and it's remembered.
@lazySingleton
class HomeAccountsGridCubit extends SettingCubit<bool> {
  HomeAccountsGridCubit(SettingsRepository r)
    : super(r, SettingKey.homeAccountsGrid, false);

  @override
  bool decode(String stored) => stored == 'true';

  @override
  String encode(bool value) => '$value';
}

/// Home's sections and quick actions, as the user arranged them (#204).
@lazySingleton
class HomeLayoutCubit extends SettingCubit<HomeLayout> {
  HomeLayoutCubit(SettingsRepository r)
    : super(r, SettingKey.homeLayout, HomeLayout.standard);

  @override
  HomeLayout decode(String stored) => HomeLayout.decode(stored);

  @override
  String encode(HomeLayout value) => value.encode();
}
