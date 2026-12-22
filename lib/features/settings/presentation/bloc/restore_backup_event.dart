part of 'restore_backup_bloc.dart';

sealed class RestoreBackupEvent {
  const RestoreBackupEvent();
}

final class RestorePickTappedEvent extends RestoreBackupEvent {
  const RestorePickTappedEvent();
}

final class RestorePasswordSubmittedEvent extends RestoreBackupEvent {
  const RestorePasswordSubmittedEvent(this.password);

  final String password;
}

final class RestoreModeChosenEvent extends RestoreBackupEvent {
  const RestoreModeChosenEvent(this.mode);

  final RestoreMode mode;
}

final class RestoreReplaceConfirmedEvent extends RestoreBackupEvent {
  const RestoreReplaceConfirmedEvent();
}

final class RestoreReplaceDeclinedEvent extends RestoreBackupEvent {
  const RestoreReplaceDeclinedEvent();
}

/// Starts again after a failure.
final class RestoreRetryEvent extends RestoreBackupEvent {
  const RestoreRetryEvent();
}
