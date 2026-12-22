import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/handlers/database/app_database.dart';
import 'package:my_hub/handlers/file_store_handler.dart';

/// Real files in a temporary directory, removed after the test.
class TempStorage {
  TempStorage() {
    root = Directory.systemTemp.createTempSync('my_hub_test');
    support = Directory('${root.path}/support')..createSync();
    transient = Directory('${root.path}/transient')..createSync();
    addTearDown(() async {
      for (final database in _databases) {
        await database.close();
      }
      if (root.existsSync()) root.deleteSync(recursive: true);
    });
  }

  late final Directory root;
  late final Directory support;
  late final Directory transient;
  final _databases = <AppDatabase>[];

  late final FileStore files = FileStore(
    supportDirectory: () async => support,
    transientDirectory: () async => transient,
  );

  AppDatabase database({List<Migration>? migrations}) {
    final database = AppDatabase(files, migrations: migrations);
    _databases.add(database);
    return database;
  }

  File hubFile(String relativePath) =>
      File('${support.path}/hub/$relativePath');

  File get databaseFile => hubFile('db/my_hub.db');

  File get sidecar => hubFile('db.initialized');

  File write(String relativePath, [String content = 'x']) =>
      hubFile(relativePath)
        ..createSync(recursive: true)
        ..writeAsStringSync(content);

  File writeTransient(String relativePath, [String content = 'x']) =>
      File('${transient.path}/$relativePath')
        ..createSync(recursive: true)
        ..writeAsStringSync(content);
}

/// A [FileStore] that lies about the size of every file, as one that changes
/// while it is being read would.
class StubFileStore extends FileStore {
  StubFileStore(TempStorage storage)
    : super(
        supportDirectory: () async => storage.support,
        transientDirectory: () async => storage.transient,
      );

  @override
  Future<int?> sizeOf(String relativePath) async =>
      ((await super.sizeOf(relativePath)) ?? 0) + 10;
}
