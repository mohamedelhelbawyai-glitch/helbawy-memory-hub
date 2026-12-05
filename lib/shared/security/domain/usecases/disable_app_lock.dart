import '../../../../core/result.dart';
import '../repositories/lock_repository.dart';

/// Call only after the owner has proved who they are.
final class DisableAppLock {
  const DisableAppLock(this._repository);

  final LockRepository _repository;

  Future<Result<void>> call() => _repository.disable();
}
