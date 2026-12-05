import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/result.dart';
import '../../preferences/domain/entities/app_preferences.dart';
import '../../preferences/domain/usecases/finish_welcome.dart';
import '../../preferences/domain/usecases/load_preferences.dart';
import '../../preferences/domain/usecases/save_language_preference.dart';
import '../../preferences/domain/usecases/save_theme_preference.dart';

part 'settings_state.dart';

/// Theme, language and welcome progress of the whole app.
class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit({
    required this._loadPreferences,
    required this._saveTheme,
    required this._saveLanguage,
    required this._finishWelcome,
  }) : super(const SettingsInitialState());

  final LoadPreferences _loadPreferences;
  final SaveThemePreference _saveTheme;
  final SaveLanguagePreference _saveLanguage;
  final FinishWelcome _finishWelcome;

  Future<void> load() async {
    emit(const SettingsLoadingState());
    await reload();
  }

  /// Reads the stored preferences again without showing a loading state.
  Future<void> reload() async {
    switch (await _loadPreferences()) {
      case Success(:final value):
        emit(SettingsLoadedState(value));
      case Failed(:final failure):
        emit(
          SettingsErrorState(
            message: failure.kind.name,
            exception: failure.exception,
            stackTrace: failure.stackTrace,
          ),
        );
    }
  }

  Future<void> setTheme(ThemePreference theme) => _apply(
    (preferences) => preferences.copyWith(theme: theme),
    () => _saveTheme(theme),
  );

  Future<void> setLanguage(LanguagePreference language) => _apply(
    (preferences) => preferences.copyWith(language: language),
    () => _saveLanguage(language),
  );

  Future<void> finishWelcome() => _apply(
    (preferences) => preferences.copyWith(isWelcomeFinished: true),
    _finishWelcome.call,
  );

  /// Shows the change at once and takes it back if it cannot be saved.
  Future<void> _apply(
    AppPreferences Function(AppPreferences) change,
    Future<Result<void>> Function() save,
  ) async {
    final before = state;
    if (before is! SettingsLoadedState) return;
    emit(
      SettingsLoadedState(
        change(before.preferences),
        saveFailureCount: before.saveFailureCount,
      ),
    );
    if (await save() case Failed()) {
      emit(
        SettingsLoadedState(
          before.preferences,
          saveFailureCount: before.saveFailureCount + 1,
        ),
      );
    }
  }
}
