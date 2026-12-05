import '../../../../core/result.dart';
import '../repositories/biometric_gateway.dart';
import '../repositories/lock_repository.dart';

/// Turning biometric unlock on needs a successful biometric confirmation.
/// Returns whether it is on afterwards.
final class SetBiometricUnlock {
  const SetBiometricUnlock(this._repository, this._biometrics);

  final LockRepository _repository;
  final BiometricGateway _biometrics;

  Future<Result<bool>> call({
    required bool isEnabled,
    required String reason,
  }) async {
    if (isEnabled && !await _biometrics.authenticate(reason)) {
      return const Success(false);
    }
    return switch (await _repository.setBiometric(isEnabled)) {
      Failed(:final failure) => Failed(failure),
      Success() => Success(isEnabled),
    };
  }
}
