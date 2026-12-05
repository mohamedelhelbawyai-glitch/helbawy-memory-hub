import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/handlers/database/app_database.dart';
import 'package:my_hub/handlers/file_store_handler.dart';
import 'package:my_hub/shared/local_data/data/repositories/local_data_repository_impl.dart';
import 'package:my_hub/shared/local_data/data/repositories/startup_cleanup.dart';

import '../../support/temp_storage.dart';

class _StuckTransient extends FileStore {
  _StuckTransient(TempStorage storage)
    : super(
        supportDirectory: () async => storage.support,
        transientDirectory: () async => storage.transient,
      );

  bool isStuck = true;

  @override
  Future<void> clearTransient() {
    if (isStuck) throw const FileSystemException('busy');
    return super.clearTransient();
  }
}

class _FailsOnceClearingStaging extends FileStore {
  _FailsOnceClearingStaging(TempStorage storage)
    : super(
        supportDirectory: () async => storage.support,
        transientDirectory: () async => storage.transient,
      );

  bool isBroken = true;

  @override
  Future<void> clearStaging() {
    if (isBroken) throw StateError('no directory yet');
    return super.clearStaging();
  }
}

void main() {
  late TempStorage storage;
  late AppDatabase database;
  late StartupCleanup cleanup;

  setUp(() {
    storage = TempStorage();
    database = storage.database();
    cleanup = StartupCleanup(storage.files, database);
  });

  Future<void> listForCleanup(String path) async {
    final db = await database.open();
    await db.insert('file_cleanup', {'relative_path': path});
  }

  Future<List<Object?>> listed() async =>
      (await (await database.open()).query('file_cleanup'))
          .map((row) => row['relative_path'])
          .toList();

  group('startup cleanup', () {
    test('removes leftovers and only the listed attachments', () async {
      await listForCleanup('attachments/old/a.pdf');
      final old = storage.write('attachments/old/a.pdf');
      final kept = storage.write('attachments/kept/b.pdf');
      final staged = storage.write('staging/t/c.pdf');
      final copy = storage.writeTransient('picked.jpg');

      await cleanup.run();

      expect(old.existsSync(), isFalse);
      expect(kept.existsSync(), isTrue);
      expect(staged.existsSync(), isFalse);
      expect(copy.existsSync(), isFalse);
      expect(await listed(), isEmpty);
    });

    test('runs once per process', () async {
      await cleanup.run();
      final staged = storage.write('staging/t/c.pdf');

      await cleanup.run();
      await cleanup.clearLeftovers();

      expect(staged.existsSync(), isTrue);
    });

    test('sweeps no attachment when the database is lost', () async {
      storage.write('db.initialized');
      final kept = storage.write('attachments/kept/b.pdf');

      await expectLater(cleanup.run(), throwsA(anything));

      expect(kept.existsSync(), isTrue);
    });

    test('sweeps no attachment next to a missing database', () async {
      final kept = storage.write('attachments/kept/b.pdf');

      await expectLater(cleanup.run(), throwsA(anything));

      expect(kept.existsSync(), isTrue);
    });

    test('tries the database again but not the leftovers', () async {
      storage.write('db.initialized');
      await expectLater(cleanup.run(), throwsA(anything));
      final staged = storage.write('staging/t/c.pdf');
      storage.sidecar.deleteSync();

      await cleanup.run();

      expect(staged.existsSync(), isTrue);
    });

    test('a transient directory that cannot be cleared is tolerated', () async {
      final files = _StuckTransient(storage);

      await StartupCleanup(files, database).run();
    });
  });

  test('a failed cleanup of leftovers is tried again', () async {
    final files = _FailsOnceClearingStaging(storage);
    final cleanup = StartupCleanup(files, database);
    final staged = storage.write('staging/t/a.pdf');

    await expectLater(cleanup.run(), throwsStateError);
    files.isBroken = false;
    await cleanup.run();

    expect(staged.existsSync(), isFalse);
  });

  group('erase all', () {
    test('removes records, files, copies and the database', () async {
      await listForCleanup('x');
      final stored = storage.write('attachments/t/a.pdf');
      final staged = storage.write('staging/t/b.pdf');
      final shared = storage.writeTransient('share_plus/a.pdf');
      final picked = storage.writeTransient('file_picker/a.pdf');

      final result = await LocalDataRepositoryImpl(
        storage.files,
        database,
        cleanup,
      ).eraseAll();

      expect(result, isA<Success<void>>());
      for (final file in [stored, staged, shared, picked]) {
        expect(file.existsSync(), isFalse);
      }
      expect(storage.databaseFile.existsSync(), isFalse);
      expect(storage.sidecar.existsSync(), isFalse);
      expect(await listed(), isEmpty);
    });

    test('works on a damaged database', () async {
      storage.write('db/my_hub.db', 'garbage ' * 100);
      storage.write('db.initialized');

      final result = await LocalDataRepositoryImpl(
        storage.files,
        database,
        cleanup,
      ).eraseAll();

      expect(result, isA<Success<void>>());
      await database.open();
    });

    test('lets startup cleanup run again', () async {
      await cleanup.run();
      await LocalDataRepositoryImpl(
        storage.files,
        database,
        cleanup,
      ).eraseAll();
      final staged = storage.write('staging/t/c.pdf');

      await cleanup.run();

      expect(staged.existsSync(), isFalse);
    });

    test('fails when copies cannot be removed, and can be retried', () async {
      final files = _StuckTransient(storage);
      await database.open();
      final localData = LocalDataRepositoryImpl(files, database, cleanup);

      final failed = await localData.eraseAll();
      expect(
        failed,
        isA<Failed<void>>().having(
          (f) => f.failure.kind,
          'kind',
          FailureKind.resetFailed,
        ),
      );
      expect(storage.databaseFile.existsSync(), isTrue);

      files.isStuck = false;
      expect(await localData.eraseAll(), isA<Success<void>>());
      expect(storage.databaseFile.existsSync(), isFalse);
    });
  });
}
