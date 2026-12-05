import '../../../../core/result.dart';
import '../repositories/preferences_repository.dart';

final class FinishWelcome {
  const FinishWelcome(this._repository);

  final PreferencesRepository _repository;

  Future<Result<void>> call() => _repository.finishWelcome();
}
