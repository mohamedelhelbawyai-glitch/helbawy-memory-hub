import '../../../../core/result.dart';
import '../entities/app_preferences.dart';

abstract interface class PreferencesRepository {
  Future<Result<AppPreferences>> load();

  Future<Result<void>> saveTheme(ThemePreference theme);

  Future<Result<void>> saveLanguage(LanguagePreference language);

  Future<Result<void>> finishWelcome();

  /// Returns every preference to its default.
  Future<Result<void>> clear();
}
