import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/result.dart';
import '../../../../shared/backup/domain/entities/backup_password_problem.dart';
import '../../../../shared/backup/domain/usecases/export_backup.dart';
import '../../../../shared/backup/domain/usecases/share_backup.dart';
import '../../../../shared/backup/domain/usecases/validate_backup_password.dart';

part 'export_backup_event.dart';
part 'export_backup_state.dart';

/// Settings > Backup > Export: choose a password, create the file, offer it.
/// No state after the form keeps the password.
class ExportBackupBloc extends Bloc<ExportBackupEvent, ExportBackupState> {
  ExportBackupBloc({
    required this._validatePassword,
    required this._exportBackup,
    required this._shareBackup,
  }) : super(const ExportBackupEditingState()) {
    on<ExportPasswordChangedEvent>(
      (event, emit) => _edit(emit, password: event.password),
    );
    on<ExportConfirmationChangedEvent>(
      (event, emit) => _edit(emit, confirmation: event.confirmation),
    );
    on<ExportCreateTappedEvent>(_onCreateTapped);
    on<ExportRetryEvent>((event, emit) {
      if (state is ExportBackupFailedState) {
        emit(const ExportBackupEditingState());
      }
    });
  }

  final ValidateBackupPassword _validatePassword;
  final ExportBackup _exportBackup;
  final ShareBackup _shareBackup;

  void _edit(
    Emitter<ExportBackupState> emit, {
    String? password,
    String? confirmation,
  }) {
    final current = state;
    if (current is! ExportBackupEditingState) return;
    final newPassword = password ?? current.password;
    final newConfirmation = confirmation ?? current.confirmation;
    emit(
      ExportBackupEditingState(
        password: newPassword,
        confirmation: newConfirmation,
        problem: _validatePassword(newPassword, newConfirmation),
      ),
    );
  }

  Future<void> _onCreateTapped(
    ExportCreateTappedEvent event,
    Emitter<ExportBackupState> emit,
  ) async {
    final current = state;
    if (current is! ExportBackupEditingState || !current.canCreate) return;
    emit(const ExportBackupCreatingState());
    final file = await _exportBackup(current.password);
    switch (file) {
      case Failed(:final failure):
        emit(_failed(failure));
      case Success(:final value):
        final shared = await _shareBackup(value);
        emit(switch (shared) {
          Success() => const ExportBackupSharedState(),
          Failed(:final failure) => _failed(failure),
        });
    }
  }

  ExportBackupFailedState _failed(Failure failure) => ExportBackupFailedState(
    message: failure.kind.name,
    exception: failure.exception,
    stackTrace: failure.stackTrace,
  );
}
