import '../../../../core/result.dart';
import '../entities/attempt_state.dart';
import '../entities/lock_after.dart';
import '../entities/lock_settings.dart';
import '../entities/pin_record.dart';

abstract interface class LockRepository {
  /// Fails when the lock is on but its data cannot be read, so the app never
  /// opens unlocked by accident.
  Future<Result<LockSettings>> load();

  /// Stores the record and turns the lock on.
  Future<Result<void>> savePin(PinRecord record);

  Future<Result<PinRecord>> readPinRecord();

  Future<Result<AttemptState>> readAttempts();

  Future<Result<void>> saveAttempts(AttemptState attempts);

  Future<Result<void>> setBiometric(bool isEnabled);

  Future<Result<void>> setLockAfter(LockAfter lockAfter);

  /// Turns the lock and biometric unlock off and removes the PIN.
  Future<Result<void>> disable();

  Future<Result<void>> eraseAll();
}
