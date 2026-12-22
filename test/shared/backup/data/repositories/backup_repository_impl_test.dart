import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/handlers/database/app_database.dart';
import 'package:my_hub/shared/backup/data/codec/backup_archive.dart';
import 'package:my_hub/shared/backup/data/codec/backup_cipher.dart';
import 'package:my_hub/shared/backup/data/codec/backup_writer.dart';
import 'package:my_hub/shared/backup/data/repositories/backup_repository_impl.dart';
import 'package:my_hub/shared/backup/domain/entities/backup_session.dart';
import 'package:my_hub/shared/backup/domain/entities/backup_summary.dart';
import 'package:my_hub/shared/backup/domain/entities/restore_mode.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/entry_type.dart';
import 'package:my_hub/shared/local_data/data/repositories/startup_cleanup.dart';
import 'package:my_hub/shared/local_data/domain/data_changes.dart';

import '../../../../support/fakes.dart';
import '../../../../support/temp_storage.dart';

/// One device: its own storage, database and repository.
class _Device {
  _Device() {
    storage = TempStorage();
    database = storage.database();
    clock = TestClock()..now = DateTime(2026, 12, 14, 10);
    bus = DataChanges();
    repository = BackupRepositoryImpl(
      database,
      storage.files,
      StartupCleanup(storage.files, database),
      bus,
      clock.call,
      cipher: const BackupCipher(iterations: 1000, chunkSize: 128),
    );
  }

  late final TempStorage storage;
  late final AppDatabase database;
  late final TestClock clock;
  late final DataChanges bus;
  late final BackupRepositoryImpl repository;

  Future<List<Map<String, Object?>>> rows(String table) async =>
      (await database.open()).query(table, orderBy: 'rowid');

  /// A certificate with a file, a note and a goal with milestones and tags.
  Future<void> fill() async {
    final db = await database.open();
    final cert = await db.insert('certificates', {
      'title': 'Cloud practitioner',
      'issuer': 'Academy',
      'issue_date': '2025-03-14',
      'created_at': 1000,
      'updated_at': 2000,
      'is_favorite': 1,
    });
    storage.write('attachments/x/cloud.pdf', 'PDF-BYTES-${'z' * 400}');
    await db.insert('certificate_files', {
      'certificate_id': cert,
      'relative_path': 'attachments/x/cloud.pdf',
      'name': 'cloud.pdf',
      'kind': 'pdf',
      'size_bytes': 1,
    });
    await db.insert('certificate_tags', {
      'certificate_id': cert,
      'position': 0,
      'label': 'aws',
    });
    final note = await db.insert('notes', {
      'title': 'سر الملاحظة',
      'body': 'UNIQUE-SECRET-BODY-TEXT',
      'note_type': 'personal',
      'is_favorite': 1,
      'created_at': 3000,
      'updated_at': 4000,
    });
    await db.insert('note_tags', {
      'note_id': note,
      'position': 0,
      'label': 'private',
    });
    final goal = await db.insert('goals', {
      'title': 'Read 24 books',
      'status': 'in_progress',
      'progress': 50,
      'created_at': 5000,
      'updated_at': 6000,
    });
    await db.insert('goal_milestones', {
      'goal_id': goal,
      'position': 0,
      'title': 'Book 1',
      'is_done': 1,
    });
    await db.insert('goal_milestones', {
      'goal_id': goal,
      'position': 1,
      'title': 'Book 2',
      'is_done': 0,
    });
    await db.insert('goal_tags', {
      'goal_id': goal,
      'position': 0,
      'label': 'books',
    });
  }

  List<File> stagedFiles() {
    final directory = Directory('${storage.support.path}/hub/staging');
    return directory.existsSync()
        ? directory.listSync(recursive: true).whereType<File>().toList()
        : [];
  }

  /// Every file under the device's storage, by relative path.
  List<File> allFiles() =>
      storage.root.listSync(recursive: true).whereType<File>().toList();
}

void main() {
  const password = 'correct horse';
  late _Device source;
  late _Device target;

  setUp(() {
    source = _Device();
    target = _Device();
  });

  T value<T>(Result<T> result) => switch (result) {
    Success(:final value) => value,
    Failed(:final failure) => fail('${failure.kind}: ${failure.exception}'),
  };

  FailureKind failureOf<T>(Result<T> result) => switch (result) {
    Failed(:final failure) => failure.kind,
    Success() => fail('expected a failure'),
  };

  Future<String> exported([String pass = password]) async {
    await source.fill();
    return value(await source.repository.export(pass));
  }

  Future<BackupSession> opened(String path, [String pass = password]) async =>
      value(await target.repository.open(path, pass));

  test('the file is named my_hub_backup_<date>.mhbackup', () async {
    final path = await exported();

    expect(path.split('/').last, 'my_hub_backup_2026-12-14.mhbackup');
    expect(File(path).existsSync(), isTrue);
  });

  test('export then restore reproduces every entry, child and file', () async {
    final path = await exported();

    final session = await opened(path);
    expect(session.entryCounts, {
      EntryType.certificate: 1,
      EntryType.note: 1,
      EntryType.goal: 1,
    });
    expect(session.attachmentCount, 1);
    final summary = value(
      await target.repository.apply(session, const ReplaceAll()),
    );

    expect(summary.restoredTotal, 3);
    expect(summary.attachments, 1);
    final cert = (await target.rows('certificates')).single;
    expect(cert['title'], 'Cloud practitioner');
    expect(cert['issuer'], 'Academy');
    expect(cert['is_favorite'], 1);
    expect(cert['created_at'], 1000);
    expect(cert['updated_at'], 2000);
    expect((await target.rows('certificate_tags')).single['label'], 'aws');
    final file = (await target.rows('certificate_files')).single;
    expect(
      target.storage
          .hubFile(file['relative_path']! as String)
          .readAsStringSync(),
      'PDF-BYTES-${'z' * 400}',
    );
    final note = (await target.rows('notes')).single;
    expect(note['title'], 'سر الملاحظة');
    expect(note['body'], 'UNIQUE-SECRET-BODY-TEXT');
    expect(note['is_favorite'], 1);
    expect((await target.rows('note_tags')).single['label'], 'private');
    expect((await target.rows('goals')).single['progress'], 50);
    expect(
      (await target.rows('goal_milestones'))
          .map((m) => (m['title'], m['is_done'])),
      [('Book 1', 1), ('Book 2', 0)],
    );
    expect((await target.rows('goal_tags')).single['label'], 'books');
  });

  test(
    'restoring onto the device that made it with Merge changes nothing',
    () async {
      final path = await exported();
      final session = value(await source.repository.open(path, password));

      final summary = value(
        await source.repository.apply(session, const MergeEntries()),
      );

      expect(summary.restoredTotal, 0);
      expect(summary.skippedTotal, 3);
      expect(await source.rows('notes'), hasLength(1));
    },
  );

  test('entries in Recently Deleted are not in the backup', () async {
    await source.fill();
    final db = await source.database.open();
    await db.insert('notes', {
      'title': 'Thrown away',
      'body': 'x',
      'note_type': 'idea',
      'created_at': 1,
      'updated_at': 1,
      'deleted_at': 9,
    });
    final path = value(await source.repository.export(password));

    final session = await opened(path);

    expect(session.entryCounts[EntryType.note], 1);
  });

  test('an empty device exports a backup that restores to nothing', () async {
    final path = value(await source.repository.export(password));

    final session = await opened(path);
    final summary = value(
      await target.repository.apply(session, const ReplaceAll()),
    );

    expect(summary.restoredTotal, 0);
    expect(await target.rows('notes'), isEmpty);
  });

  test('a wrong password is reported and nothing changes', () async {
    final path = await exported();
    await target.fill();

    final result = await target.repository.open(path, 'wrong horse');

    expect(failureOf(result), FailureKind.backupWrongPasswordOrDamaged);
    expect(await target.rows('notes'), hasLength(1));
    expect(target.stagedFiles(), isEmpty);
  });

  test(
    'a damaged file is reported with the same message as a wrong password',
    () async {
      final path = await exported();
      final bytes = await File(path).readAsBytes();
      await File(path)
          .writeAsBytes(Uint8List.fromList(bytes)..[bytes.length ~/ 2] ^= 1);

      expect(
        failureOf(await target.repository.open(path, password)),
        FailureKind.backupWrongPasswordOrDamaged,
      );
    },
  );

  test('a file cut short is reported as damaged', () async {
    final path = await exported();
    final bytes = await File(path).readAsBytes();
    await File(path).writeAsBytes(bytes.sublist(0, bytes.length - 5));

    expect(
      failureOf(await target.repository.open(path, password)),
      FailureKind.backupWrongPasswordOrDamaged,
    );
  });

  test('another kind of file is not a backup', () async {
    final other = File('${target.storage.root.path}/photo.jpg')
      ..writeAsBytesSync(
        utf8.encode('This is just some text and not a backup file at all.'),
      );

    expect(
      failureOf(await target.repository.open(other.path, password)),
      FailureKind.backupNotABackup,
    );
  });

  test('a backup made by a newer version asks for an update', () async {
    final file = File('${target.storage.root.path}/newer.mhbackup');
    final writer = await BackupWriter.create(
      file,
      password,
      cipher: const BackupCipher(iterations: 1000, chunkSize: 128),
    );
    await BackupArchiveWriter(writer)
        .writeManifest({'format': 1, 'schemaVersion': 99});
    await writer.close();

    expect(
      failureOf(await target.repository.open(file.path, password)),
      FailureKind.backupFromNewerVersion,
    );
  });

  test(
    'an authentic archive with a manifest that is not one is not a backup',
    () async {
      final file = File('${target.storage.root.path}/odd.mhbackup');
      final writer = await BackupWriter.create(
        file,
        password,
        cipher: const BackupCipher(iterations: 1000, chunkSize: 128),
      );
      await writer.add([0, 0, 0, 4, 110, 111, 112, 101]); // "nope"
      await writer.close();

      expect(
        failureOf(await target.repository.open(file.path, password)),
        FailureKind.backupNotABackup,
      );
    },
  );

  test(
    'an attachment path that tries to leave the folder is refused',
    () async {
      final file = File('${target.storage.root.path}/evil.mhbackup');
      final writer = await BackupWriter.create(
        file,
        password,
        cipher: const BackupCipher(iterations: 1000, chunkSize: 128),
      );
      final archive = BackupArchiveWriter(writer);
      await archive.writeManifest({'format': 1, 'schemaVersion': 4});
      await archive.writeFile('../../etc/evil', 1, Stream.value([1]));
      await writer.close();

      expect(
        failureOf(await target.repository.open(file.path, password)),
        FailureKind.backupNotABackup,
      );
      expect(target.allFiles().where((f) => f.path.endsWith('evil')), isEmpty);
    },
  );

  test('a certificate whose file the backup lacks is not a backup', () async {
    final file = File('${target.storage.root.path}/missing.mhbackup');
    final writer = await BackupWriter.create(
      file,
      password,
      cipher: const BackupCipher(iterations: 1000, chunkSize: 128),
    );
    await BackupArchiveWriter(writer).writeManifest({
      'format': 1,
      'schemaVersion': 4,
      'certificates': [
        {
          'id': 1,
          'title': 'A',
          'issuer': 'x',
          'issue_date': '2025-01-01',
          'created_at': 1,
          'updated_at': 1,
        },
      ],
      'certificate_files': [
        {
          'certificate_id': 1,
          'relative_path': 'attachments/a/b.pdf',
          'name': 'b.pdf',
          'kind': 'pdf',
          'size_bytes': 1,
        },
      ],
    });
    await writer.close();

    expect(
      failureOf(await target.repository.open(file.path, password)),
      FailureKind.backupNotABackup,
    );
  });

  test(
    'opening changes nothing; discarding removes the staged files',
    () async {
      final path = await exported();
      await target.fill();
      final before = await target.rows('notes');

      final session = await opened(path);

      expect(await target.rows('notes'), before);
      expect(target.stagedFiles(), isNotEmpty);

      await target.repository.discard(session);
      await target.repository.discard(session);

      expect(target.stagedFiles(), isEmpty);
    },
  );

  test(
    'no plain copy of the data is left outside the database and attachments',
    () async {
      final path = await exported();
      final session = await opened(path);
      value(await target.repository.apply(session, const ReplaceAll()));

      for (final device in [source, target]) {
        for (final file in device.allFiles()) {
          final isDatabase = file.path.contains('/db/');
          final isAttachment = file.path.contains('/attachments/');
          final isBackup = file.path.endsWith('.mhbackup');
          if (isDatabase || isAttachment || isBackup) continue;
          expect(
            latin1.decode(file.readAsBytesSync()),
            isNot(contains('UNIQUE-SECRET-BODY-TEXT')),
            reason: file.path,
          );
        }
      }
      final backupBytes = latin1.decode(File(path).readAsBytesSync());
      expect(backupBytes, isNot(contains('UNIQUE-SECRET-BODY-TEXT')));
      expect(backupBytes, isNot(contains('PDF-BYTES')));
      expect(backupBytes, isNot(contains('Cloud practitioner')));
    },
  );

  test('the password never appears in a failure', () async {
    final path = await exported();

    final result = await target.repository.open(path, 'a-very-secret-password');

    final failure = (result as Failed<BackupSession>).failure;
    expect(
      '${failure.kind} ${failure.exception} ${failure.stackTrace}',
      isNot(contains('a-very-secret-password')),
    );
  });

  test('a new export removes the one that was never shared', () async {
    await source.fill();
    final first = value(await source.repository.export(password));
    source.clock.now = DateTime(2026, 12, 15);

    final second = value(await source.repository.export(password));

    expect(File(first).existsSync(), isFalse);
    expect(File(second).existsSync(), isTrue);
    expect(second.split('/').last, 'my_hub_backup_2026-12-15.mhbackup');
  });

  test('two exports of the same data are different files', () async {
    await source.fill();
    final first = File(value(await source.repository.export(password)))
        .readAsBytesSync();
    final second = File(value(await source.repository.export(password)))
        .readAsBytesSync();

    expect(first, isNot(second));
  });

  test(
    'a file the database lists but the device lost is left out, not fatal',
    () async {
      await source.fill();
      source.storage.hubFile('attachments/x/cloud.pdf').deleteSync();

      final path = value(await source.repository.export(password));
      final session = await opened(path);

      expect(session.attachmentCount, 0);
      expect(session.entryCounts[EntryType.certificate], 1);
    },
  );

  test('a failed export leaves no half written file', () async {
    await source.fill();
    // A file that shrinks while it is read cannot be written as promised.
    final file = source.storage.hubFile('attachments/x/cloud.pdf');
    final db = await source.database.open();
    await db.update('certificate_files', {
      'relative_path': 'attachments/x/cloud.pdf',
    });
    file.writeAsStringSync('x' * 400);
    final broken = BackupRepositoryImpl(
      source.database,
      _GrowingFiles(source.storage),
      StartupCleanup(source.storage.files, source.database),
      source.bus,
      source.clock.call,
      cipher: const BackupCipher(iterations: 1000, chunkSize: 128),
    );

    final result = await broken.export(password);

    expect(result, isA<Failed<String>>());
    expect(
      source.allFiles().where((f) => f.path.endsWith('.mhbackup')),
      isEmpty,
    );
  });

  test('summary type is the domain one', () async {
    final path = await exported();
    final summary = value(
      await target.repository.apply(await opened(path), const MergeEntries()),
    );

    expect(summary, isA<BackupSummary>());
  });
}

/// Reports a size that differs from the bytes it then delivers.
class _GrowingFiles extends StubFileStore {
  _GrowingFiles(super.storage);
}
