import '../../../../core/result.dart';
import '../entities/app_preferences.dart';
import '../repositories/preferences_repository.dart';

final class SaveThemePreference {
  const SaveThemePreference(this._repository);

  final PreferencesRepository _repository;

  Future<Result<void>> call(ThemePreference theme) =>
      _repository.saveTheme(theme);
}
