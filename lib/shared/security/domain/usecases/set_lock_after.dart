import '../../../../core/result.dart';
import '../entities/lock_after.dart';
import '../repositories/lock_repository.dart';

final class SetLockAfter {
  const SetLockAfter(this._repository);

  final LockRepository _repository;

  Future<Result<void>> call(LockAfter lockAfter) =>
      _repository.setLockAfter(lockAfter);
}
