import '../../../../core/result.dart';
import '../entities/lock_settings.dart';
import '../repositories/biometric_gateway.dart';
import '../repositories/lock_repository.dart';

typedef LockOverview = ({LockSettings settings, bool isBiometricAvailable});

final class LoadLockSettings {
  const LoadLockSettings(this._repository, this._biometrics);

  final LockRepository _repository;
  final BiometricGateway _biometrics;

  Future<Result<LockOverview>> call() async {
    switch (await _repository.load()) {
      case Failed(:final failure):
        return Failed(failure);
      case Success(value: final settings):
        final isAvailable = await _biometrics.isAvailable();
        return Success((settings: settings, isBiometricAvailable: isAvailable));
    }
  }
}
