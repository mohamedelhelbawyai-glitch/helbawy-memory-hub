import '../../../../core/clock.dart';
import '../../../../core/result.dart';
import '../entities/attempt_state.dart';
import '../repositories/biometric_gateway.dart';
import '../repositories/lock_repository.dart';

/// Returns whether the owner proved who they are with a biometric.
final class UnlockWithBiometrics {
  const UnlockWithBiometrics(this._repository, this._biometrics, this._now);

  final LockRepository _repository;
  final BiometricGateway _biometrics;
  final Clock _now;

  Future<Result<bool>> call(String reason) async {
    switch (await _repository.readAttempts()) {
      case Failed(:final failure):
        return Failed(failure);
      case Success(:final value):
        if (value.remainingAt(_now()) > Duration.zero) {
          return const Success(false);
        }
    }
    if (!await _biometrics.authenticate(reason)) return const Success(false);
    return switch (await _repository.saveAttempts(AttemptState.none)) {
      Failed(:final failure) => Failed(failure),
      Success() => const Success(true),
    };
  }
}
