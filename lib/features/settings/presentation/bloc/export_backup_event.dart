part of 'export_backup_bloc.dart';

sealed class ExportBackupEvent {
  const ExportBackupEvent();
}

final class ExportPasswordChangedEvent extends ExportBackupEvent {
  const ExportPasswordChangedEvent(this.password);

  final String password;
}

final class ExportConfirmationChangedEvent extends ExportBackupEvent {
  const ExportConfirmationChangedEvent(this.confirmation);

  final String confirmation;
}

final class ExportCreateTappedEvent extends ExportBackupEvent {
  const ExportCreateTappedEvent();
}

/// Starts again after a failure.
final class ExportRetryEvent extends ExportBackupEvent {
  const ExportRetryEvent();
}
