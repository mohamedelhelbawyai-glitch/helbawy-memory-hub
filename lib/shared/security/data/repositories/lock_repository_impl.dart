import '../../../../core/result.dart';
import '../../../../handlers/preferences_handler.dart';
import '../../../../handlers/secure_storage_handler.dart';
import '../../domain/entities/attempt_state.dart';
import '../../domain/entities/lock_after.dart';
import '../../domain/entities/lock_settings.dart';
import '../../domain/entities/pin_record.dart';
import '../../domain/repositories/install_marker.dart';
import '../../domain/repositories/lock_repository.dart';
import '../models/attempt_state_model.dart';
import '../models/pin_record_model.dart';

abstract final class LockPreferenceKeys {
  static const installed = 'installed';
  static const lockEnabled = 'lockEnabled';
  static const lockAfterMinutes = 'lockAfterMinutes';
}

abstract final class SecureKeys {
  static const pinRecord = 'pinRecord';
  static const biometricEnabled = 'biometricEnabled';
  static const attempts = 'attempts';
}

final class LockRepositoryImpl implements LockRepository {
  const LockRepositoryImpl(this._preferences, this._secure, this._marker);

  final PreferencesHandler _preferences;
  final SecureStorageHandler _secure;
  final InstallMarker _marker;

  @override
  Future<Result<LockSettings>> load() => _read(() async {
    await _wipeLeftoversOnFirstRun();
    await _acceptRestoredSettings();
    final lockAfter = LockAfter.fromMinutes(
      await _preferences.readInt(LockPreferenceKeys.lockAfterMinutes),
    );
    if (!await _isLockEnabled()) return LockSettings(lockAfter: lockAfter);

    await _requirePinRecord();
    return LockSettings(
      isEnabled: true,
      isBiometricEnabled:
          await _secure.read(SecureKeys.biometricEnabled) == 'true',
      lockAfter: lockAfter,
      attempts: await _storedAttempts(),
    );
  });

  @override
  Future<Result<void>> savePin(PinRecord record) => _write(() async {
    final isChange = await _isLockEnabled();
    // Everything that can fail comes before the write that takes effect.
    await _secure.delete(SecureKeys.attempts);
    if (!isChange) await _secure.delete(SecureKeys.biometricEnabled);
    await _secure.write(SecureKeys.pinRecord, PinRecordModel.encode(record));
    if (!isChange) {
      await _preferences.writeBool(LockPreferenceKeys.lockEnabled, value: true);
    }
  });

  @override
  Future<Result<PinRecord>> readPinRecord() => _read(_requirePinRecord);

  @override
  Future<Result<AttemptState>> readAttempts() => _read(_storedAttempts);

  @override
  Future<Result<void>> saveAttempts(AttemptState attempts) => _write(
    () =>
        _secure.write(SecureKeys.attempts, AttemptStateModel.encode(attempts)),
  );

  @override
  Future<Result<void>> setBiometric(bool isEnabled) =>
      _write(() => _secure.write(SecureKeys.biometricEnabled, '$isEnabled'));

  @override
  Future<Result<void>> setLockAfter(LockAfter lockAfter) => _write(
    () => _preferences.writeInt(
      LockPreferenceKeys.lockAfterMinutes,
      lockAfter.minutes,
    ),
  );

  @override
  Future<Result<void>> disable() => _write(() async {
    await _secure.delete(SecureKeys.biometricEnabled);
    await _secure.delete(SecureKeys.attempts);
    await _preferences.writeBool(LockPreferenceKeys.lockEnabled, value: false);
    await _discardUnusedPinRecord();
  });

  @override
  Future<Result<void>> eraseAll() =>
      Result.guard(FailureKind.resetFailed, () async {
        // The lock marker goes last, so a failed wipe leaves the app closed.
        await _secure.deleteAll();
        await _preferences.remove(LockPreferenceKeys.lockAfterMinutes);
        await _preferences.remove(LockPreferenceKeys.lockEnabled);
      });

  /// The iOS keychain survives an uninstall; a new install must not inherit it.
  Future<void> _wipeLeftoversOnFirstRun() async {
    if (await _preferences.readBool(LockPreferenceKeys.installed) ?? false) {
      return;
    }
    await _secure.deleteAll();
    await _preferences.writeBool(LockPreferenceKeys.installed, value: true);
  }

  /// A backup carries the settings but neither the PIN nor the marker. Without
  /// the marker, a lock with no PIN was restored and cannot be honoured. With
  /// it, a missing PIN stays an error.
  ///
  /// The marker is made on every load, so a half made one gets completed.
  Future<void> _acceptRestoredSettings() async {
    if (!await _marker.exists()) await _dropLockWithoutPin();
    await _marker.create();
  }

  Future<void> _dropLockWithoutPin() async {
    if (await _isLockEnabled() &&
        await _secure.read(SecureKeys.pinRecord) == null) {
      await _preferences.remove(LockPreferenceKeys.lockAfterMinutes);
      await _preferences.remove(LockPreferenceKeys.lockEnabled);
    }
  }

  Future<bool> _isLockEnabled() async =>
      await _preferences.readBool(LockPreferenceKeys.lockEnabled) ?? false;

  Future<void> _discardUnusedPinRecord() async {
    try {
      await _secure.delete(SecureKeys.pinRecord);
    } on Exception {
      // The lock is already off, and the next savePin overwrites the record.
    }
  }

  Future<PinRecord> _requirePinRecord() async {
    final stored = await _secure.read(SecureKeys.pinRecord);
    if (stored == null) throw StateError('The PIN record is missing');
    return PinRecordModel.decode(stored);
  }

  Future<AttemptState> _storedAttempts() async {
    final stored = await _secure.read(SecureKeys.attempts);
    return stored == null
        ? AttemptState.none
        : AttemptStateModel.decode(stored);
  }

  Future<Result<T>> _read<T>(Future<T> Function() action) =>
      Result.guard(FailureKind.storageUnreadable, action);

  Future<Result<void>> _write(Future<void> Function() action) =>
      Result.guard(FailureKind.saveFailed, action);
}
