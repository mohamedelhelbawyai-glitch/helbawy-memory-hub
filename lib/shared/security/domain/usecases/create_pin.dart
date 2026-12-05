import '../../../../core/result.dart';
import '../repositories/lock_repository.dart';
import '../repositories/pin_hasher.dart';

final class CreatePin {
  const CreatePin(this._repository, this._hasher);

  final LockRepository _repository;
  final PinHasher _hasher;

  Future<Result<void>> call(String pin) async {
    final record = await Result.guard(
      FailureKind.saveFailed,
      () => _hasher.create(pin),
    );
    return switch (record) {
      Failed(:final failure) => Failed(failure),
      Success(:final value) => _repository.savePin(value),
    };
  }
}
