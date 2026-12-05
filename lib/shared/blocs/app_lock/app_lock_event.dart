part of 'app_lock_bloc.dart';

sealed class AppLockEvent extends Equatable {
  const AppLockEvent();

  @override
  List<Object?> get props => [];
}

/// Events that read or write storage. They run one at a time, so a slow read
/// can never overwrite the result of a later change.
sealed class AppLockStorageEvent extends AppLockEvent {
  const AppLockStorageEvent();
}

/// First load, and retry after an error.
final class AppLockLoadEvent extends AppLockStorageEvent {
  const AppLockLoadEvent();
}

/// Reads the stored settings again, keeping the app unlocked.
final class AppLockRefreshEvent extends AppLockStorageEvent {
  const AppLockRefreshEvent();
}

final class AppLockLockNowEvent extends AppLockEvent {
  const AppLockLockNowEvent();
}

/// The owner proved who they are on the lock screen.
final class AppLockUnlockEvent extends AppLockEvent {
  const AppLockUnlockEvent();
}

final class AppLockHiddenEvent extends AppLockEvent {
  const AppLockHiddenEvent();
}

final class AppLockResumedEvent extends AppLockEvent {
  const AppLockResumedEvent();
}

final class AppLockBiometricToggleEvent extends AppLockStorageEvent {
  const AppLockBiometricToggleEvent({
    required this.isEnabled,
    required this.reason,
  });

  final bool isEnabled;
  final String reason;

  @override
  List<Object?> get props => [isEnabled, reason];
}

final class AppLockLockAfterChangeEvent extends AppLockStorageEvent {
  const AppLockLockAfterChangeEvent(this.lockAfter);

  final LockAfter lockAfter;

  @override
  List<Object?> get props => [lockAfter];
}

/// Send only after the PIN or a biometric has been verified.
final class AppLockDisableEvent extends AppLockStorageEvent {
  const AppLockDisableEvent();
}

final class AppLockEraseEvent extends AppLockStorageEvent {
  const AppLockEraseEvent();
}
