import 'dart:async';

import 'package:my_hub/core/result.dart';
import 'package:my_hub/shared/backup/domain/entities/backup_session.dart';
import 'package:my_hub/shared/backup/domain/entities/backup_summary.dart';
import 'package:my_hub/shared/backup/domain/entities/restore_mode.dart';
import 'package:my_hub/shared/backup/domain/repositories/backup_file_picker.dart';
import 'package:my_hub/shared/backup/domain/repositories/backup_repository.dart';
import 'package:my_hub/shared/backup/domain/repositories/backup_sharing.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/entry_type.dart';

class FakeBackupSession implements BackupSession {
  FakeBackupSession({
    this.entryCounts = const {
      EntryType.certificate: 1,
      EntryType.note: 2,
      EntryType.goal: 3,
    },
    this.attachmentCount = 4,
  });

  @override
  final Map<EntryType, int> entryCounts;

  @override
  final int attachmentCount;

  bool isDiscarded = false;
}

class FakeBackupRepository implements BackupRepository {
  final exported = <String>[];
  final opened = <(String, String)>[];
  final applied = <(BackupSession, RestoreMode)>[];
  final discarded = <BackupSession>[];

  FailureKind? exportFailure;
  FailureKind? openFailure;
  FailureKind? applyFailure;
  Completer<void>? holdExport;
  Completer<void>? holdOpen;
  Completer<void>? holdApply;

  String exportPath = '/tmp/my_hub_backup.mhbackup';
  final session = FakeBackupSession();
  BackupSummary summary = const BackupSummary(
    restored: {EntryType.certificate: 1, EntryType.note: 2, EntryType.goal: 3},
    skipped: {EntryType.note: 1},
    attachments: 4,
  );

  /// The passwords that open the fake backup; any other fails.
  String? correctPassword = 'correct password';

  @override
  Future<Result<String>> export(String password) async {
    exported.add(password);
    await holdExport?.future;
    if (exportFailure case final kind?) return Failed(Failure(kind));
    return Success(exportPath);
  }

  @override
  Future<Result<BackupSession>> open(String path, String password) async {
    opened.add((path, password));
    await holdOpen?.future;
    if (openFailure case final kind?) return Failed(Failure(kind));
    if (correctPassword != null && password != correctPassword) {
      return const Failed(Failure(FailureKind.backupWrongPasswordOrDamaged));
    }
    return Success(session);
  }

  @override
  Future<Result<BackupSummary>> apply(
    BackupSession session,
    RestoreMode mode,
  ) async {
    applied.add((session, mode));
    await holdApply?.future;
    if (applyFailure case final kind?) return Failed(Failure(kind));
    return Success(summary);
  }

  @override
  Future<void> discard(BackupSession session) async => discarded.add(session);
}

class FakeBackupSharing implements BackupSharing {
  final shared = <String>[];
  FailureKind? failure;
  Completer<void>? hold;

  @override
  Future<Result<void>> share(String path) async {
    shared.add(path);
    await hold?.future;
    if (failure case final kind?) return Failed(Failure(kind));
    return const Success(null);
  }
}

class FakeBackupFilePicker implements BackupFilePicker {
  String? path = '/tmp/picked.mhbackup';
  int picks = 0;

  @override
  Future<String?> pick() async {
    picks++;
    return path;
  }
}
