import 'package:intl/intl.dart';

import 'gen/app_localizations.dart';

/// Dates in 0–9 in every language, like amounts ([MoneyFormat]); intl
/// would otherwise write Bengali and Nepali dates in their own digits.
/// Per isolate.
void useLatinDigits() {
  for (final locale in AppLocalizations.supportedLocales) {
    DateFormat.useNativeDigitsByDefaultFor(locale.languageCode, false);
  }
}
