import '../../../../core/result.dart';
import '../entities/app_preferences.dart';
import '../repositories/preferences_repository.dart';

final class SaveLanguagePreference {
  const SaveLanguagePreference(this._repository);

  final PreferencesRepository _repository;

  Future<Result<void>> call(LanguagePreference language) =>
      _repository.saveLanguage(language);
}
