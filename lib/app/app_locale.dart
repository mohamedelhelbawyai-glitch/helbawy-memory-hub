import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart' show DateFormat;

/// Arabic when the phone is set to Arabic, English for every other language.
Locale resolveAppLocale(List<Locale>? preferred, Iterable<Locale> supported) {
  final isArabic = preferred?.firstOrNull?.languageCode == 'ar';
  return Locale(isArabic ? 'ar' : 'en');
}

/// Arabic dates use Arabic month names with Western digits, including those
/// the Material date picker draws.
void useWesternDigits() => DateFormat.useNativeDigitsByDefaultFor('ar', false);
