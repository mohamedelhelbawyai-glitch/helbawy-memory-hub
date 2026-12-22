part of 'restore_backup_bloc.dart';

sealed class RestoreBackupState extends Equatable {
  const RestoreBackupState();

  /// While true, leaving the page is not possible: something is running.
  bool get isBusy => false;

  @override
  List<Object?> get props => [];
}

/// Nothing chosen yet.
final class RestoreBackupIdleState extends RestoreBackupState {
  const RestoreBackupIdleState();
}

/// A file was chosen; its password is asked. [error] is the failure of the
/// last attempt, if there was one.
final class RestoreBackupAskingPasswordState extends RestoreBackupState {
  const RestoreBackupAskingPasswordState(this.path, {this.error});

  final String path;
  final String? error;

  @override
  List<Object?> get props => [path, error];
}

final class RestoreBackupOpeningState extends RestoreBackupState {
  const RestoreBackupOpeningState(this.path);

  final String path;

  @override
  bool get isBusy => true;

  @override
  List<Object?> get props => [path];
}

/// The backup is open: Replace all data or Merge.
final class RestoreBackupChoosingModeState extends RestoreBackupState {
  const RestoreBackupChoosingModeState(this.session);

  final BackupSession session;

  @override
  List<Object?> get props => [session];
}

final class RestoreBackupConfirmingReplaceState extends RestoreBackupState {
  const RestoreBackupConfirmingReplaceState(this.session);

  final BackupSession session;

  @override
  List<Object?> get props => [session];
}

final class RestoreBackupRestoringState extends RestoreBackupState {
  const RestoreBackupRestoringState();

  @override
  bool get isBusy => true;
}

final class RestoreBackupDoneState extends RestoreBackupState {
  const RestoreBackupDoneState(this.summary);

  final BackupSummary summary;

  @override
  List<Object?> get props => [summary];
}

final class RestoreBackupFailedState extends RestoreBackupState {
  const RestoreBackupFailedState({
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
