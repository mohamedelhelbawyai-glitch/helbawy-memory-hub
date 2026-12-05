import '../../../../core/result.dart';
import '../../../../handlers/preferences_handler.dart';
import '../../domain/entities/app_preferences.dart';
import '../../domain/repositories/preferences_repository.dart';

abstract final class PreferenceKeys {
  static const theme = 'themeMode';
  static const language = 'language';
  static const welcomeFinished = 'welcomeFinished';
}

final class PreferencesRepositoryImpl implements PreferencesRepository {
  const PreferencesRepositoryImpl(this._preferences);

  final PreferencesHandler _preferences;

  @override
  Future<Result<AppPreferences>> load() {
    return Result.guard(FailureKind.storageUnreadable, () async {
      final theme = await _preferences.readString(PreferenceKeys.theme);
      final language = await _preferences.readString(PreferenceKeys.language);
      final isWelcomeFinished = await _preferences.readBool(
        PreferenceKeys.welcomeFinished,
      );
      return AppPreferences(
        theme: ThemePreference.values.asNameMap()[theme] ?? .system,
        language: LanguagePreference.values.asNameMap()[language] ?? .system,
        isWelcomeFinished: isWelcomeFinished ?? false,
      );
    });
  }

  @override
  Future<Result<void>> saveTheme(ThemePreference theme) =>
      _save(() => _preferences.writeString(PreferenceKeys.theme, theme.name));

  @override
  Future<Result<void>> saveLanguage(LanguagePreference language) => _save(
    () => _preferences.writeString(PreferenceKeys.language, language.name),
  );

  @override
  Future<Result<void>> finishWelcome() => _save(
    () => _preferences.writeBool(PreferenceKeys.welcomeFinished, value: true),
  );

  @override
  Future<Result<void>> clear() {
    return Result.guard(FailureKind.resetFailed, () async {
      await _preferences.remove(PreferenceKeys.theme);
      await _preferences.remove(PreferenceKeys.language);
      await _preferences.remove(PreferenceKeys.welcomeFinished);
    });
  }

  Future<Result<void>> _save(Future<void> Function() write) =>
      Result.guard(FailureKind.saveFailed, write);
}
