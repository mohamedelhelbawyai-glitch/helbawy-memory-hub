import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import '../preferences/domain/entities/app_preferences.dart';
import '../security/domain/entities/lock_after.dart';

/// Translated names of the preference values.
extension PreferenceLabels on AppLocalizations {
  String themeName(ThemePreference theme) => switch (theme) {
    ThemePreference.light => themeLight,
    ThemePreference.dark => themeDark,
    ThemePreference.system => themeSystem,
  };

  /// Each language is written in its own script.
  String languageName(LanguagePreference language) => switch (language) {
    LanguagePreference.english => 'English',
    LanguagePreference.arabic => 'العربية',
    LanguagePreference.system => langSystem,
  };

  String lockAfterName(LockAfter lockAfter) => switch (lockAfter) {
    LockAfter.immediately => lockAfterNow,
    LockAfter.oneMinute => lockAfter1,
    LockAfter.fiveMinutes => lockAfter5,
    LockAfter.fifteenMinutes => lockAfter15,
  };
}

/// What the phone itself is set to, for the "System" options.
extension PhoneSettings on BuildContext {
  String get followingPhoneTheme {
    final l10n = AppLocalizations.of(this);
    final isDark = MediaQuery.platformBrightnessOf(this) == Brightness.dark;
    return l10n.followingPhone(isDark ? l10n.phoneDark : l10n.phoneLight);
  }

  String get followingPhoneLanguage {
    final l10n = AppLocalizations.of(this);
    final phone = View.of(this).platformDispatcher.locale.languageCode;
    return l10n.followingPhone(phone == 'ar' ? l10n.phoneAr : l10n.phoneEn);
  }
}
