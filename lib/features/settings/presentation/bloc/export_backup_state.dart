part of 'export_backup_bloc.dart';

sealed class ExportBackupState extends Equatable {
  const ExportBackupState();

  @override
  List<Object?> get props => [];
}

/// The password and its confirmation are being typed.
final class ExportBackupEditingState extends ExportBackupState {
  const ExportBackupEditingState({
    this.password = '',
    this.confirmation = '',
    this.problem,
  });

  final String password;
  final String confirmation;

  /// Why the password cannot be used yet; null when it can.
  final BackupPasswordProblem? problem;

  bool get canCreate => password.isNotEmpty && problem == null;

  /// Too short is shown once something is typed; a mismatch once the
  /// confirmation is typed.
  BackupPasswordProblem? get shownProblem => switch (problem) {
    BackupPasswordProblem.tooShort when password.isNotEmpty =>
      BackupPasswordProblem.tooShort,
    BackupPasswordProblem.mismatch when confirmation.isNotEmpty =>
      BackupPasswordProblem.mismatch,
    _ => null,
  };

  @override
  List<Object?> get props => [password, confirmation, problem];
}

final class ExportBackupCreatingState extends ExportBackupState {
  const ExportBackupCreatingState();
}

/// The file was handed to the share sheet and the sheet is closed.
final class ExportBackupSharedState extends ExportBackupState {
  const ExportBackupSharedState();
}

final class ExportBackupFailedState extends ExportBackupState {
  const ExportBackupFailedState({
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
