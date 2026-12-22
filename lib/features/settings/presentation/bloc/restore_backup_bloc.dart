import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/result.dart';
import '../../../../shared/backup/domain/entities/backup_session.dart';
import '../../../../shared/backup/domain/entities/backup_summary.dart';
import '../../../../shared/backup/domain/entities/restore_mode.dart';
import '../../../../shared/backup/domain/usecases/discard_backup_session.dart';
import '../../../../shared/backup/domain/usecases/open_backup.dart';
import '../../../../shared/backup/domain/usecases/pick_backup_file.dart';
import '../../../../shared/backup/domain/usecases/restore_backup.dart';

part 'restore_backup_event.dart';
part 'restore_backup_state.dart';

/// Settings > Backup > Restore: pick the file, its password, Replace all data
/// or Merge, and the summary. The opened backup is always discarded.
class RestoreBackupBloc extends Bloc<RestoreBackupEvent, RestoreBackupState> {
  RestoreBackupBloc({
    required this._pickFile,
    required this._openBackup,
    required this._restoreBackup,
    required this._discardSession,
  }) : super(const RestoreBackupIdleState()) {
    on<RestorePickTappedEvent>(_onPickTapped);
    on<RestorePasswordSubmittedEvent>(_onPasswordSubmitted);
    on<RestoreModeChosenEvent>(_onModeChosen);
    on<RestoreReplaceConfirmedEvent>(_onReplaceConfirmed);
    on<RestoreReplaceDeclinedEvent>(_onReplaceDeclined);
    on<RestoreRetryEvent>((event, emit) {
      if (state is RestoreBackupFailedState) {
        emit(const RestoreBackupIdleState());
      }
    });
  }

  final PickBackupFile _pickFile;
  final OpenBackup _openBackup;
  final RestoreBackup _restoreBackup;
  final DiscardBackupSession _discardSession;

  Future<void> _onPickTapped(
    RestorePickTappedEvent event,
    Emitter<RestoreBackupState> emit,
  ) async {
    if (state is! RestoreBackupIdleState) return;
    final path = await _pickFile();
    if (path != null) emit(RestoreBackupAskingPasswordState(path));
  }

  Future<void> _onPasswordSubmitted(
    RestorePasswordSubmittedEvent event,
    Emitter<RestoreBackupState> emit,
  ) async {
    final current = state;
    if (current is! RestoreBackupAskingPasswordState) return;
    emit(RestoreBackupOpeningState(current.path));
    final opened = await _openBackup(current.path, event.password);
    switch (opened) {
      case Success(:final value):
        emit(RestoreBackupChoosingModeState(value));
      case Failed(:final failure):
        emit(
          failure.kind == FailureKind.backupWrongPasswordOrDamaged
              ? RestoreBackupAskingPasswordState(
                  current.path,
                  error: failure.kind.name,
                )
              : _failed(failure),
        );
    }
  }

  Future<void> _onModeChosen(
    RestoreModeChosenEvent event,
    Emitter<RestoreBackupState> emit,
  ) async {
    final current = state;
    if (current is! RestoreBackupChoosingModeState) return;
    switch (event.mode) {
      case ReplaceAll():
        emit(RestoreBackupConfirmingReplaceState(current.session));
      case MergeEntries():
        await _restore(current.session, event.mode, emit);
    }
  }

  Future<void> _onReplaceConfirmed(
    RestoreReplaceConfirmedEvent event,
    Emitter<RestoreBackupState> emit,
  ) async {
    final current = state;
    if (current is! RestoreBackupConfirmingReplaceState) return;
    await _restore(current.session, const ReplaceAll(), emit);
  }

  void _onReplaceDeclined(
    RestoreReplaceDeclinedEvent event,
    Emitter<RestoreBackupState> emit,
  ) {
    final current = state;
    if (current is RestoreBackupConfirmingReplaceState) {
      emit(RestoreBackupChoosingModeState(current.session));
    }
  }

  Future<void> _restore(
    BackupSession session,
    RestoreMode mode,
    Emitter<RestoreBackupState> emit,
  ) async {
    emit(const RestoreBackupRestoringState());
    final result = await _restoreBackup(session, mode);
    await _discardSession(session);
    emit(switch (result) {
      Success(:final value) => RestoreBackupDoneState(value),
      Failed(:final failure) => _failed(failure),
    });
  }

  RestoreBackupFailedState _failed(Failure failure) => RestoreBackupFailedState(
    message: failure.kind.name,
    exception: failure.exception,
    stackTrace: failure.stackTrace,
  );

  /// Whatever was opened and not restored is removed with the page.
  @override
  Future<void> close() async {
    final current = state;
    switch (current) {
      case RestoreBackupChoosingModeState(:final session) ||
          RestoreBackupConfirmingReplaceState(:final session):
        await _discardSession(session);
      default:
    }
    return super.close();
  }
}
