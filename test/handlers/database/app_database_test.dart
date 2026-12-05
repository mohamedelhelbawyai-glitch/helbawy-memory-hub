import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/handlers/database/app_database.dart';
import 'package:my_hub/handlers/database/app_schema.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../support/temp_storage.dart';

Future<void> _createNotes(DatabaseExecutor db) =>
    db.execute('CREATE TABLE notes (body TEXT)');

Future<void> _broken(DatabaseExecutor db) => db.execute('NOT SQL');

void main() {
  late TempStorage storage;
  setUp(() => storage = TempStorage());

  Future<void> addRow(AppDatabase database) async {
    final db = await database.open();
    await db.insert('file_cleanup', {'relative_path': 'kept'});
  }

  Future<int> rows(AppDatabase database) async =>
      (await (await database.open()).query('file_cleanup')).length;

  test('creates schema version 1 and marks it with the sidecar', () async {
    final db = await storage.database().open();

    expect(await db.getVersion(), 1);
    final tables = await db.query('sqlite_master', columns: ['name']);
    expect(
      tables.map((row) => row['name']),
      containsAll([
        'file_cleanup',
        'certificates',
        'certificates_listing',
        'certificate_tags',
        'certificate_files',
      ]),
    );
    expect(storage.sidecar.existsSync(), isTrue);
  });

  test('turns foreign keys on and keeps temporary data in memory', () async {
    final db = await storage.database().open();

    expect((await db.rawQuery('PRAGMA foreign_keys')).single.values.single, 1);
    expect((await db.rawQuery('PRAGMA temp_store')).single.values.single, 2);
  });

  test('populated data survives a reopen', () async {
    final first = storage.database();
    await addRow(first);
    await first.close();

    expect(await rows(storage.database()), 1);
  });

  test('a later migration keeps the earlier data', () async {
    final first = storage.database();
    await addRow(first);
    await first.close();

    final upgraded = storage.database(
      migrations: [...appMigrations, _createNotes],
    );

    expect(await rows(upgraded), 1);
    expect(await (await upgraded.open()).getVersion(), 2);
  });

  test('refuses a database from a newer version', () async {
    final newer = storage.database(
      migrations: [...appMigrations, _createNotes],
    );
    await addRow(newer);
    await newer.close();

    await expectLater(storage.database().open(), throwsA(anything));
    expect(
      await rows(
        storage.database(migrations: [...appMigrations, _createNotes]),
      ),
      1,
    );
  });

  test('a failed migration leaves the stored data as it was', () async {
    final first = storage.database();
    await addRow(first);
    await first.close();

    await expectLater(
      storage.database(migrations: [...appMigrations, _broken]).open(),
      throwsA(anything),
    );

    expect(await rows(storage.database()), 1);
  });

  test('a failed open is tried again', () async {
    storage.write('attachments/a/file.pdf');
    final database = storage.database();
    await expectLater(database.open(), throwsA(anything));

    Directory(storage.hubFile('attachments').path).deleteSync(recursive: true);

    expect(await rows(database), 0);
  });

  test('a damaged file is kept byte for byte', () async {
    storage.write('db/my_hub.db', 'this is not a database ' * 200);
    storage.write('db.initialized');
    final bytes = storage.databaseFile.readAsBytesSync();

    await expectLater(storage.database().open(), throwsA(anything));
    await expectLater(storage.database().open(), throwsA(anything));

    expect(storage.databaseFile.readAsBytesSync(), bytes);
  });

  for (final isEmpty in [false, true]) {
    final state = isEmpty ? 'empty' : 'missing';
    test('a sidecar with a $state database is refused', () async {
      storage.write('db.initialized');
      if (isEmpty) storage.write('db/my_hub.db', '');

      await expectLater(storage.database().open(), throwsA(anything));

      expect(storage.databaseFile.existsSync(), isEmpty);
    });
  }

  test('no new database replaces one while attachments exist', () async {
    storage.write('attachments/a/file.pdf');

    await expectLater(storage.database().open(), throwsA(anything));
    await expectLater(storage.database().open(), throwsA(anything));

    expect(storage.sidecar.existsSync(), isFalse);
  });

  test('a valid database lacking the sidecar gets it', () async {
    final first = storage.database();
    await addRow(first);
    await first.close();
    storage.sidecar.deleteSync();

    expect(await rows(storage.database()), 1);
    expect(storage.sidecar.existsSync(), isTrue);
  });

  test('delete removes the sidecar, database and journals', () async {
    final database = storage.database();
    await addRow(database);
    final journal = storage.write('db/my_hub.db-journal');

    await database.delete();

    expect(storage.sidecar.existsSync(), isFalse);
    expect(storage.databaseFile.existsSync(), isFalse);
    expect(journal.existsSync(), isFalse);
    expect(await rows(database), 0);
  });
}
