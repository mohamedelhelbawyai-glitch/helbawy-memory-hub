import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/settings/presentation/bloc/export_backup_bloc.dart';
import 'package:my_hub/shared/backup/domain/entities/backup_password_problem.dart';
import 'package:my_hub/shared/backup/domain/usecases/export_backup.dart';
import 'package:my_hub/shared/backup/domain/usecases/share_backup.dart';
import 'package:my_hub/shared/backup/domain/usecases/validate_backup_password.dart';

import '../../../../support/backup_fakes.dart';

void main() {
  late FakeBackupRepository backup;
  late FakeBackupSharing sharing;
  late ExportBackupBloc bloc;

  setUp(() {
    backup = FakeBackupRepository();
    sharing = FakeBackupSharing();
    bloc = ExportBackupBloc(
      validatePassword: const ValidateBackupPassword(),
      exportBackup: ExportBackup(backup),
      shareBackup: ShareBackup(sharing),
    );
    addTearDown(bloc.close);
  });

  ExportBackupEditingState editing() => bloc.state as ExportBackupEditingState;

  Future<void> type(String password, [String? confirmation]) async {
    bloc.add(ExportPasswordChangedEvent(password));
    bloc.add(ExportConfirmationChangedEvent(confirmation ?? password));
    await pumpEventQueue();
  }

  test('starts empty: nothing can be created and nothing is shown', () {
    expect(editing().canCreate, isFalse);
    expect(editing().shownProblem, isNull);
  });

  test('a short password is a problem once something is typed', () async {
    bloc.add(const ExportPasswordChangedEvent('abc'));
    await pumpEventQueue();

    expect(editing().problem, BackupPasswordProblem.tooShort);
    expect(editing().shownProblem, BackupPasswordProblem.tooShort);
    expect(editing().canCreate, isFalse);
  });

  test('a mismatch is shown only after the confirmation is typed', () async {
    bloc.add(const ExportPasswordChangedEvent('12345678'));
    await pumpEventQueue();
    expect(editing().problem, BackupPasswordProblem.mismatch);
    expect(editing().shownProblem, isNull);

    bloc.add(const ExportConfirmationChangedEvent('1234567'));
    await pumpEventQueue();
    expect(editing().shownProblem, BackupPasswordProblem.mismatch);
    expect(editing().canCreate, isFalse);
  });

  test('a valid password allows Create', () async {
    await type('12345678');

    expect(editing().problem, isNull);
    expect(editing().canCreate, isTrue);
  });

  test('Create with a problem does nothing', () async {
    await type('1234567');

    bloc.add(const ExportCreateTappedEvent());
    await pumpEventQueue();

    expect(backup.exported, isEmpty);
    expect(bloc.state, isA<ExportBackupEditingState>());
  });

  test('creates, shares the file, then is Shared', () async {
    await type('12345678');
    final states = <ExportBackupState>[];
    bloc.stream.listen(states.add);

    bloc.add(const ExportCreateTappedEvent());
    await pumpEventQueue();

    expect(backup.exported, ['12345678']);
    expect(sharing.shared, [backup.exportPath]);
    expect(states, [
      isA<ExportBackupCreatingState>(),
      isA<ExportBackupSharedState>(),
    ]);
  });

  test('while creating, a second tap creates nothing more', () async {
    await type('12345678');
    backup.holdExport = Completer<void>();

    bloc.add(const ExportCreateTappedEvent());
    await pumpEventQueue();
    expect(bloc.state, isA<ExportBackupCreatingState>());
    bloc.add(const ExportCreateTappedEvent());
    bloc.add(const ExportPasswordChangedEvent('other-password'));
    await pumpEventQueue();
    backup.holdExport!.complete();
    await pumpEventQueue();

    expect(backup.exported, hasLength(1));
  });

  test('no state after the form holds the password', () async {
    await type('12345678');

    bloc.add(const ExportCreateTappedEvent());
    await pumpEventQueue();

    expect('${bloc.state.props}', isNot(contains('12345678')));
  });

  test('a failed export is a Failed state with the failure', () async {
    await type('12345678');
    backup.exportFailure = FailureKind.backupFailed;

    bloc.add(const ExportCreateTappedEvent());
    await pumpEventQueue();

    final state = bloc.state as ExportBackupFailedState;
    expect(state.message, 'backupFailed');
    expect(state.isRetryable, isTrue);
    expect(sharing.shared, isEmpty);
  });

  test('out of storage is reported as such', () async {
    await type('12345678');
    backup.exportFailure = FailureKind.storageFull;

    bloc.add(const ExportCreateTappedEvent());
    await pumpEventQueue();

    expect((bloc.state as ExportBackupFailedState).message, 'storageFull');
  });

  test('a share sheet that fails is a Failed state too', () async {
    await type('12345678');
    sharing.failure = FailureKind.actionFailed;

    bloc.add(const ExportCreateTappedEvent());
    await pumpEventQueue();

    expect((bloc.state as ExportBackupFailedState).message, 'actionFailed');
  });

  test('Retry starts again with empty fields', () async {
    await type('12345678');
    backup.exportFailure = FailureKind.backupFailed;
    bloc.add(const ExportCreateTappedEvent());
    await pumpEventQueue();

    bloc.add(const ExportRetryEvent());
    await pumpEventQueue();

    expect(editing().password, '');
    expect(editing().confirmation, '');
  });

  test('typing is ignored once creating has begun', () async {
    await type('12345678');
    backup.holdExport = Completer<void>();
    bloc.add(const ExportCreateTappedEvent());
    await pumpEventQueue();

    bloc.add(const ExportPasswordChangedEvent('changed!'));
    await pumpEventQueue();

    expect(bloc.state, isA<ExportBackupCreatingState>());
    backup.holdExport!.complete();
    await pumpEventQueue();
  });
}
