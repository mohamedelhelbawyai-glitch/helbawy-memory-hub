part of 'settings_cubit.dart';

sealed class SettingsState extends Equatable {
  const SettingsState();

  @override
  List<Object?> get props => [];
}

final class SettingsInitialState extends SettingsState {
  const SettingsInitialState();
}

final class SettingsLoadingState extends SettingsState {
  const SettingsLoadingState();
}

final class SettingsLoadedState extends SettingsState {
  const SettingsLoadedState(this.preferences, {this.saveFailureCount = 0});

  final AppPreferences preferences;

  /// Grows with every failed save, so the UI can report each one.
  final int saveFailureCount;

  @override
  List<Object?> get props => [preferences, saveFailureCount];
}

final class SettingsErrorState extends SettingsState {
  const SettingsErrorState({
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
