import '../../../../core/result.dart';
import '../entities/app_preferences.dart';
import '../repositories/preferences_repository.dart';

final class LoadPreferences {
  const LoadPreferences(this._repository);

  final PreferencesRepository _repository;

  Future<Result<AppPreferences>> call() => _repository.load();
}
