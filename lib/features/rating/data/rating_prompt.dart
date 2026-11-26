import 'package:in_app_review/in_app_review.dart';
import 'package:injectable/injectable.dart';

import '../../../core/db/app_database.dart';
import '../../settings/domain/setting_key.dart';
import '../../settings/domain/settings_repository.dart';

/// Kharcha's page on Google Play: where "Rate it" and "Share" point.
const String playListingUrl =
    'https://play.google.com/store/apps/details?id=com.expensetracker.kharcha';

/// Opens Kharcha's store page, where the user can rate it.
abstract interface class AppStore {
  Future<void> openListing();
}

@prod
@LazySingleton(as: AppStore)
class PlayStore implements AppStore {
  @override
  Future<void> openListing() => InAppReview.instance.openStoreListing();
}

/// Records instead of leaving the app: tests.
@test
@LazySingleton(as: AppStore)
class FakeAppStore implements AppStore {
  int opened = 0;

  @override
  Future<void> openListing() async => opened++;
}

/// When to ask for a rating (DECISIONS #155): only once the app has
/// earned it (10 entries, the first at least 3 days old), at most once a
/// week after "Not now", and never again after "Rate it".
@lazySingleton
class RatingPrompt {
  RatingPrompt(this._db, this._settings);

  final AppDatabase _db;
  final SettingsRepository _settings;

  static const int minEntries = 10;
  static const Duration minAge = Duration(days: 3);
  static const Duration snooze = Duration(days: 7);

  /// Stored in [SettingKey.ratingNextAsk] once the user chose "Rate it".
  static const String never = 'never';

  Future<bool> due({DateTime? now}) async {
    final at = (now ?? DateTime.now()).toUtc();
    final next = await _settings.read(SettingKey.ratingNextAsk);
    if (next == never) return false;
    if (at.millisecondsSinceEpoch < (int.tryParse(next) ?? 0)) return false;
    final row = await _db
        .customSelect(
          'SELECT COUNT(*) AS n, MIN(created_at) AS first '
          'FROM transactions WHERE deleted_at IS NULL',
          readsFrom: {_db.transactions},
        )
        .getSingle();
    final first = row.readNullable<int>('first');
    return row.read<int>('n') >= minEntries &&
        first != null &&
        at.millisecondsSinceEpoch - first >= minAge.inMilliseconds;
  }

  /// "Not now", or the sheet closed without a choice: ask again in a week.
  Future<void> later({DateTime? now}) => _settings.write(
    SettingKey.ratingNextAsk,
    '${(now ?? DateTime.now()).toUtc().add(snooze).millisecondsSinceEpoch}',
  );

  /// "Rate it": the store can't say whether they finished, so trust them.
  Future<void> rated() => _settings.write(SettingKey.ratingNextAsk, never);
}
