import 'package:flutter/widgets.dart';

/// Arabic when the phone is set to Arabic, English for every other language.
Locale resolveAppLocale(List<Locale>? preferred, Iterable<Locale> supported) {
  final isArabic = preferred?.firstOrNull?.languageCode == 'ar';
  return Locale(isArabic ? 'ar' : 'en');
}
