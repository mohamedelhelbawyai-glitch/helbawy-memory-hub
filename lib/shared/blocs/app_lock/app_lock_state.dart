part of 'app_lock_bloc.dart';

sealed class AppLockState extends Equatable {
  const AppLockState();

  @override
  List<Object?> get props => [];
}

final class AppLockInitialState extends AppLockState {
  const AppLockInitialState();
}

final class AppLockLoadingState extends AppLockState {
  const AppLockLoadingState();
}

final class AppLockLoadedState extends AppLockState {
  const AppLockLoadedState({
    required this.settings,
    required this.isBiometricAvailable,
    required this.isLocked,
    this.isCovered = false,
    this.saveFailureCount = 0,
    this.eraseCount = 0,
  });

  final LockSettings settings;
  final bool isBiometricAvailable;
  final bool isLocked;

  /// True while the app is in the background with the lock on.
  final bool isCovered;

  /// Grows with every failed save, so the UI can report each one.
  final int saveFailureCount;

  /// Grows each time all data is erased.
  final int eraseCount;

  bool get isEnabled => settings.isEnabled;

  bool get isBiometricOn =>
      settings.isEnabled && settings.isBiometricEnabled && isBiometricAvailable;

  AppLockLoadedState copyWith({
    LockSettings? settings,
    bool? isBiometricAvailable,
    bool? isLocked,
    bool? isCovered,
    int? saveFailureCount,
    int? eraseCount,
  }) {
    return AppLockLoadedState(
      settings: settings ?? this.settings,
      isBiometricAvailable: isBiometricAvailable ?? this.isBiometricAvailable,
      isLocked: isLocked ?? this.isLocked,
      isCovered: isCovered ?? this.isCovered,
      saveFailureCount: saveFailureCount ?? this.saveFailureCount,
      eraseCount: eraseCount ?? this.eraseCount,
    );
  }

  @override
  List<Object?> get props => [
    settings,
    isBiometricAvailable,
    isLocked,
    isCovered,
    saveFailureCount,
    eraseCount,
  ];
}

final class AppLockErrorState extends AppLockState {
  const AppLockErrorState({
    required this.message,
    this.code,
    this.exception,
    this.stackTrace,
    this.isRetryable = true,
  });

  /// Localization key of the failure; the UI translates it.
  final String message;
  final int? code;
  final Object? exception;
  final StackTrace? stackTrace;
  final bool isRetryable;

  @override
  List<Object?> get props => [message, code, exception, isRetryable];
}
