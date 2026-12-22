import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/settings/presentation/bloc/restore_backup_bloc.dart';
import 'package:my_hub/shared/backup/domain/entities/restore_mode.dart';
import 'package:my_hub/shared/backup/domain/usecases/discard_backup_session.dart';
import 'package:my_hub/shared/backup/domain/usecases/open_backup.dart';
import 'package:my_hub/shared/backup/domain/usecases/pick_backup_file.dart';
import 'package:my_hub/shared/backup/domain/usecases/restore_backup.dart';

import '../../../../support/backup_fakes.dart';

void main() {
  late FakeBackupRepository backup;
  late FakeBackupFilePicker picker;
  late RestoreBackupBloc bloc;

  RestoreBackupBloc build() {
    final bloc = RestoreBackupBloc(
      pickFile: PickBackupFile(picker),
      openBackup: OpenBackup(backup),
      restoreBackup: RestoreBackup(backup),
      discardSession: DiscardBackupSession(backup),
    );
    addTearDown(bloc.close);
    return bloc;
  }

  setUp(() {
    backup = FakeBackupRepository();
    picker = FakeBackupFilePicker();
    bloc = build();
  });

  Future<void> send(RestoreBackupEvent event) async {
    bloc.add(event);
    await pumpEventQueue();
  }

  Future<void> pickAndOpen([String password = 'correct password']) async {
    await send(const RestorePickTappedEvent());
    await send(RestorePasswordSubmittedEvent(password));
  }

  test('starts idle and not busy', () {
    expect(bloc.state, isA<RestoreBackupIdleState>());
    expect(bloc.state.isBusy, isFalse);
  });

  test('choosing a file asks for its password', () async {
    await send(const RestorePickTappedEvent());

    expect(bloc.state, RestoreBackupAskingPasswordState(picker.path!));
  });

  test('closing the picker without a file stays idle', () async {
    picker.path = null;

    await send(const RestorePickTappedEvent());

    expect(bloc.state, isA<RestoreBackupIdleState>());
  });

  test(
    'the right password opens the backup and shows the mode choice',
    () async {
      await pickAndOpen();

      final state = bloc.state as RestoreBackupChoosingModeState;
      expect(state.session, backup.session);
      expect(backup.opened, [(picker.path!, 'correct password')]);
    },
  );

  test('while opening, the page is busy', () async {
    await send(const RestorePickTappedEvent());
    backup.holdOpen = Completer<void>();

    bloc.add(const RestorePasswordSubmittedEvent('correct password'));
    await pumpEventQueue();

    expect(bloc.state, isA<RestoreBackupOpeningState>());
    expect(bloc.state.isBusy, isTrue);
    backup.holdOpen!.complete();
    await pumpEventQueue();
  });

  test('a wrong password asks again, with no attempt limit', () async {
    await pickAndOpen('wrong 1');
    var state = bloc.state as RestoreBackupAskingPasswordState;
    expect(state.error, 'backupWrongPasswordOrDamaged');
    expect(state.path, picker.path);

    await send(const RestorePasswordSubmittedEvent('wrong 2'));
    state = bloc.state as RestoreBackupAskingPasswordState;
    expect(state.error, 'backupWrongPasswordOrDamaged');

    await send(const RestorePasswordSubmittedEvent('correct password'));
    expect(bloc.state, isA<RestoreBackupChoosingModeState>());
    expect(backup.opened, hasLength(3));
  });

  for (final kind in [
    FailureKind.backupNotABackup,
    FailureKind.backupFromNewerVersion,
    FailureKind.backupFailed,
    FailureKind.storageFull,
  ]) {
    test('${kind.name} ends in a failure state', () async {
      backup.openFailure = kind;

      await pickAndOpen();

      expect((bloc.state as RestoreBackupFailedState).message, kind.name);
    });
  }

  test('Retry after a failure goes back to choosing a file', () async {
    backup.openFailure = FailureKind.backupNotABackup;
    await pickAndOpen();

    await send(const RestoreRetryEvent());

    expect(bloc.state, isA<RestoreBackupIdleState>());
  });

  test('Merge restores at once and shows the summary', () async {
    await pickAndOpen();

    await send(const RestoreModeChosenEvent(MergeEntries()));

    expect(bloc.state, RestoreBackupDoneState(backup.summary));
    expect(backup.applied.single.$2, isA<MergeEntries>());
    expect(backup.discarded, [backup.session]);
  });

  test('Replace all data asks first, and Decline goes back', () async {
    await pickAndOpen();

    await send(const RestoreModeChosenEvent(ReplaceAll()));
    expect(bloc.state, isA<RestoreBackupConfirmingReplaceState>());
    expect(backup.applied, isEmpty);

    await send(const RestoreReplaceDeclinedEvent());
    expect(bloc.state, isA<RestoreBackupChoosingModeState>());
    expect(backup.applied, isEmpty);
  });

  test('confirming Replace restores and shows the summary', () async {
    await pickAndOpen();
    await send(const RestoreModeChosenEvent(ReplaceAll()));

    await send(const RestoreReplaceConfirmedEvent());

    expect(bloc.state, RestoreBackupDoneState(backup.summary));
    expect(backup.applied.single.$2, isA<ReplaceAll>());
  });

  test(
    'while restoring the page is busy and further events are ignored',
    () async {
      await pickAndOpen();
      backup.holdApply = Completer<void>();

      bloc.add(const RestoreModeChosenEvent(MergeEntries()));
      await pumpEventQueue();
      expect(bloc.state, isA<RestoreBackupRestoringState>());
      expect(bloc.state.isBusy, isTrue);

      bloc.add(const RestoreModeChosenEvent(ReplaceAll()));
      bloc.add(const RestoreReplaceConfirmedEvent());
      bloc.add(const RestoreRetryEvent());
      await pumpEventQueue();
      expect(bloc.state, isA<RestoreBackupRestoringState>());

      backup.holdApply!.complete();
      await pumpEventQueue();
      expect(bloc.state, isA<RestoreBackupDoneState>());
      expect(backup.applied, hasLength(1));
    },
  );

  test('a restore that fails is a failure state and still discards', () async {
    await pickAndOpen();
    backup.applyFailure = FailureKind.backupFailed;

    await send(const RestoreModeChosenEvent(MergeEntries()));

    expect((bloc.state as RestoreBackupFailedState).message, 'backupFailed');
    expect(backup.discarded, [backup.session]);
  });

  test('an out-of-storage restore is reported as such', () async {
    await pickAndOpen();
    backup.applyFailure = FailureKind.storageFull;

    await send(const RestoreModeChosenEvent(MergeEntries()));

    expect((bloc.state as RestoreBackupFailedState).message, 'storageFull');
  });

  test('leaving the page with an opened backup discards it', () async {
    await pickAndOpen();

    await bloc.close();

    expect(backup.discarded, [backup.session]);
  });

  test('leaving while the Replace question is open discards it too', () async {
    await pickAndOpen();
    await send(const RestoreModeChosenEvent(ReplaceAll()));

    await bloc.close();

    expect(backup.discarded, [backup.session]);
  });

  test('leaving after a finished restore discards nothing twice', () async {
    await pickAndOpen();
    await send(const RestoreModeChosenEvent(MergeEntries()));

    await bloc.close();

    expect(backup.discarded, hasLength(1));
  });

  test('picking again is ignored once a file is chosen', () async {
    await send(const RestorePickTappedEvent());

    await send(const RestorePickTappedEvent());

    expect(picker.picks, 1);
  });
}
