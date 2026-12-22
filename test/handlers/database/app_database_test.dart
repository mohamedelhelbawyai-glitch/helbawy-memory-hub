import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/handlers/database/app_database.dart';
import 'package:my_hub/handlers/database/app_schema.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../support/temp_storage.dart';

Future<void> _createDummyNext(DatabaseExecutor db) =>
    db.execute('CREATE TABLE dummy_next (body TEXT)');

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

  test('creates schema version 6 and marks it with the sidecar', () async {
    final db = await storage.database().open();

    expect(await db.getVersion(), 6);
    final tables = await db.query('sqlite_master', columns: ['name']);
    expect(
      tables.map((row) => row['name']),
      containsAll([
        'file_cleanup',
        'certificates',
        'certificates_listing',
        'certificate_tags',
        'certificate_files',
        'notes',
        'notes_listing',
        'note_tags',
        'note_drafts',
        'goals',
        'goals_listing',
        'goal_milestones',
        'goal_tags',
        'skills',
        'skills_listing',
        'skill_tags',
        'skill_certificates',
        'skill_certificates_by_certificate',
        'learning_topics',
        'learning_topics_listing',
        'learning_topics_by_skill',
        'learning_topic_links',
        'learning_topic_tags',
      ]),
    );
    expect(storage.sidecar.existsSync(), isTrue);
  });

  test(
    'upgrades from v1 to v2 keeping existing certificates data intact',
    () async {
      final v1 = storage.database(migrations: [appMigrations.first]);
      final v1Db = await v1.open();
      expect(await v1Db.getVersion(), 1);
      await v1Db.insert('file_cleanup', {'relative_path': 'pending/a.pdf'});
      final certId = await v1Db.insert('certificates', {
        'title': 'Cloud',
        'issuer': 'Academy',
        'issue_date': '2025-03-14',
        'created_at': 1000,
        'updated_at': 1000,
      });
      await v1Db.insert('certificate_tags', {
        'certificate_id': certId,
        'position': 0,
        'label': 'aws',
      });
      await v1Db.insert('certificate_files', {
        'certificate_id': certId,
        'relative_path': 'attachments/a/proof.pdf',
        'name': 'proof.pdf',
        'kind': 'pdf',
        'size_bytes': 1024,
      });
      await v1.close();

      final v2 = storage.database(migrations: appMigrations.take(2).toList());
      final v2Db = await v2.open();

      expect(await v2Db.getVersion(), 2);
      final tables = await v2Db.query('sqlite_master', columns: ['name']);
      expect(
        tables.map((row) => row['name']),
        containsAll(['notes', 'notes_listing', 'note_tags', 'note_drafts']),
      );
      expect(
        (await v2Db.query('file_cleanup')).single['relative_path'],
        'pending/a.pdf',
      );
      expect((await v2Db.query('certificates')).single['title'], 'Cloud');
      expect((await v2Db.query('certificate_tags')).single['label'], 'aws');
      expect(
        (await v2Db.query('certificate_files')).single['name'],
        'proof.pdf',
      );
    },
  );

  test('enforces notes CHECK constraints and ON DELETE CASCADE', () async {
    final db = await storage.database().open();

    await expectLater(
      db.insert('notes', {
        'title': 'T',
        'body': 'B',
        'note_type': 'invalid',
        'created_at': 1,
        'updated_at': 1,
      }),
      throwsA(isA<DatabaseException>()),
    );
    await expectLater(
      db.insert('notes', {
        'title': 'T',
        'body': 'B',
        'note_type': 'idea',
        'is_favorite': 2,
        'created_at': 1,
        'updated_at': 1,
      }),
      throwsA(isA<DatabaseException>()),
    );

    final noteId = await db.insert('notes', {
      'title': 'T',
      'body': 'B',
      'note_type': 'idea',
      'created_at': 1,
      'updated_at': 1,
    });
    await db.insert('note_tags', {
      'note_id': noteId,
      'position': 0,
      'label': 'tag',
    });

    await expectLater(
      db.insert('note_drafts', {
        'draft_key': 'new',
        'note_id': noteId,
        'title': 'T',
        'body': 'B',
        'note_type': 'idea',
        'tags_json': '[]',
        'updated_at': 1,
      }),
      throwsA(isA<DatabaseException>()),
    );
    await expectLater(
      db.insert('note_drafts', {
        'draft_key': 'edit:${noteId + 1}',
        'note_id': noteId,
        'title': 'T',
        'body': 'B',
        'note_type': 'idea',
        'tags_json': '[]',
        'updated_at': 1,
      }),
      throwsA(isA<DatabaseException>()),
    );

    await db.insert('note_drafts', {
      'draft_key': 'edit:$noteId',
      'note_id': noteId,
      'title': 'Edited',
      'body': 'B',
      'note_type': 'work',
      'tags_json': '[]',
      'updated_at': 2,
    });

    await db.delete('notes', where: 'id = ?', whereArgs: [noteId]);

    expect(await db.query('note_tags'), isEmpty);
    expect(await db.query('note_drafts'), isEmpty);
  });

  test(
    'upgrades from v2 to the latest keeping certificates and notes',
    () async {
      final v2 = storage.database(migrations: appMigrations.take(2).toList());
      final v2Db = await v2.open();
      expect(await v2Db.getVersion(), 2);
      await v2Db.insert('certificates', {
        'title': 'Cloud',
        'issuer': 'Academy',
        'issue_date': '2025-03-14',
        'created_at': 1000,
        'updated_at': 1000,
      });
      await v2Db.insert('notes', {
        'title': 'Idea',
        'body': 'B',
        'note_type': 'idea',
        'created_at': 1000,
        'updated_at': 1000,
      });
      await v2.close();

      final v3Db = await storage.database().open();
      expect(await v3Db.getVersion(), 6);
      final tables = await v3Db.query('sqlite_master', columns: ['name']);
      expect(
        tables.map((row) => row['name']),
        containsAll(['goals', 'goals_listing', 'goal_milestones', 'goal_tags']),
      );
      expect((await v3Db.query('certificates')).single['title'], 'Cloud');
      expect((await v3Db.query('notes')).single['title'], 'Idea');
    },
  );

  group('migration 4: certificate favorite', () {
    Future<Database> openAt(int version) => storage
        .database(migrations: appMigrations.take(version).toList())
        .open();

    const certificate = {
      'title': 'Cloud',
      'issuer': 'Academy',
      'issue_date': '2025-03-14',
      'created_at': 1000,
      'updated_at': 1000,
    };

    test('a v3 database keeps every row and gets favorite 0', () async {
      final v3 = storage.database(migrations: appMigrations.take(3).toList());
      final v3Db = await v3.open();
      await v3Db.insert('certificates', certificate);
      await v3Db.insert('notes', {
        'title': 'Idea',
        'body': 'B',
        'note_type': 'idea',
        'created_at': 1000,
        'updated_at': 1000,
      });
      await v3Db.insert('goals', {
        'title': 'Read',
        'status': 'planned',
        'progress': 0,
        'created_at': 1000,
        'updated_at': 1000,
      });
      await v3.close();

      final v4Db = await storage.database().open();

      expect(await v4Db.getVersion(), 6);
      expect((await v4Db.query('certificates')).single['is_favorite'], 0);
      expect((await v4Db.query('notes')).single['title'], 'Idea');
      expect((await v4Db.query('goals')).single['title'], 'Read');
    });

    test('is_favorite defaults to 0 and accepts only 0 or 1', () async {
      final db = await storage.database().open();

      final id = await db.insert('certificates', certificate);
      await db.update('certificates', {'is_favorite': 1});

      expect(
        (await db.query(
          'certificates',
          where: 'id = ?',
          whereArgs: [id],
        )).single['is_favorite'],
        1,
      );
      await expectLater(
        db.update('certificates', {'is_favorite': 2}),
        throwsA(isA<DatabaseException>()),
      );
    });

    test('version 3 has no favorite column', () async {
      final db = await openAt(3);

      final columns = await db.rawQuery('PRAGMA table_info(certificates)');

      expect(
        columns.map((column) => column['name']),
        isNot(contains('is_favorite')),
      );
    });
  });

  test('enforces goals CHECK constraints and ON DELETE CASCADE', () async {
    final db = await storage.database().open();

    Map<String, Object?> goal({
      String status = 'planned',
      int progress = 0,
      int? completedAt,
    }) => {
      'title': 'Read',
      'status': status,
      'progress': progress,
      'completed_at': completedAt,
      'created_at': 1,
      'updated_at': 1,
    };

    await expectLater(
      db.insert('goals', goal(status: 'unknown')),
      throwsA(isA<DatabaseException>()),
    );
    await expectLater(
      db.insert('goals', goal(progress: -1)),
      throwsA(isA<DatabaseException>()),
    );
    await expectLater(
      db.insert('goals', goal(progress: 101)),
      throwsA(isA<DatabaseException>()),
    );
    await expectLater(
      db.insert('goals', goal(status: 'done')),
      throwsA(isA<DatabaseException>()),
    );
    await expectLater(
      db.insert('goals', goal(completedAt: 5)),
      throwsA(isA<DatabaseException>()),
    );

    final goalId = await db.insert(
      'goals',
      goal(status: 'done', progress: 100, completedAt: 5),
    );

    await expectLater(
      db.insert('goal_milestones', {
        'goal_id': goalId,
        'position': 0,
        'title': '  ',
      }),
      throwsA(isA<DatabaseException>()),
    );

    await db.insert('goal_milestones', {
      'goal_id': goalId,
      'position': 0,
      'title': 'Chapter 1',
    });
    await db.insert('goal_tags', {
      'goal_id': goalId,
      'position': 0,
      'label': 'books',
    });

    await db.delete('goals', where: 'id = ?', whereArgs: [goalId]);
    expect(await db.query('goal_milestones'), isEmpty);
    expect(await db.query('goal_tags'), isEmpty);
  });

  test(
    'upgrades from v3 to the latest keeping certificates, notes and goals',
    () async {
      final v3 = storage.database(migrations: appMigrations.take(3).toList());
      final v3Db = await v3.open();
      expect(await v3Db.getVersion(), 3);
      await v3Db.insert('certificates', {
        'title': 'Cloud',
        'issuer': 'Academy',
        'issue_date': '2025-03-14',
        'created_at': 1000,
        'updated_at': 1000,
      });
      await v3Db.insert('notes', {
        'title': 'Idea',
        'body': 'B',
        'note_type': 'idea',
        'created_at': 1000,
        'updated_at': 1000,
      });
      await v3Db.insert('goals', {
        'title': 'Read',
        'status': 'planned',
        'progress': 0,
        'created_at': 1000,
        'updated_at': 1000,
      });
      await v3.close();

      final v4Db = await storage.database().open();
      expect(await v4Db.getVersion(), 6);
      final tables = await v4Db.query('sqlite_master', columns: ['name']);
      expect(
        tables.map((row) => row['name']),
        containsAll([
          'skills',
          'skills_listing',
          'skill_tags',
          'skill_certificates',
          'skill_certificates_by_certificate',
        ]),
      );
      expect((await v4Db.query('certificates')).single['title'], 'Cloud');
      expect((await v4Db.query('notes')).single['title'], 'Idea');
      expect((await v4Db.query('goals')).single['title'], 'Read');
    },
  );

  group('skills constraints', () {
    late Database db;

    Map<String, Object?> skill({
      String level = 'beginner',
      int years = 0,
      int favorite = 0,
    }) => {
      'name': 'Dart',
      'level': level,
      'years_of_experience': years,
      'is_favorite': favorite,
      'created_at': 1,
      'updated_at': 1,
    };

    Future<int> certificate() => db.insert('certificates', {
      'title': 'Cloud',
      'issuer': 'Academy',
      'issue_date': '2025-03-14',
      'created_at': 1,
      'updated_at': 1,
    });

    setUp(() async => db = await storage.database().open());

    test('reject an unknown level', () async {
      await expectLater(
        db.insert('skills', skill(level: 'expert')),
        throwsA(isA<DatabaseException>()),
      );
    });

    test('reject years outside 0 to 60', () async {
      await expectLater(
        db.insert('skills', skill(years: -1)),
        throwsA(isA<DatabaseException>()),
      );
      await expectLater(
        db.insert('skills', skill(years: 61)),
        throwsA(isA<DatabaseException>()),
      );
      await db.insert('skills', skill(years: 60));
    });

    test('reject a favorite flag other than 0 or 1', () async {
      await expectLater(
        db.insert('skills', skill(favorite: 2)),
        throwsA(isA<DatabaseException>()),
      );
    });

    test('reject a second identical certificate link', () async {
      final skillId = await db.insert('skills', skill());
      final certificateId = await certificate();
      final link = {'skill_id': skillId, 'certificate_id': certificateId};
      await db.insert('skill_certificates', link);

      await expectLater(
        db.insert('skill_certificates', link),
        throwsA(isA<DatabaseException>()),
      );
    });

    test('deleting a skill row removes its tags and links', () async {
      final skillId = await db.insert('skills', skill());
      final certificateId = await certificate();
      await db.insert('skill_tags', {
        'skill_id': skillId,
        'position': 0,
        'label': 'mobile',
      });
      await db.insert('skill_certificates', {
        'skill_id': skillId,
        'certificate_id': certificateId,
      });

      await db.delete('skills', where: 'id = ?', whereArgs: [skillId]);

      expect(await db.query('skill_tags'), isEmpty);
      expect(await db.query('skill_certificates'), isEmpty);
      expect(await db.query('certificates'), hasLength(1));
    });
  });

  test(
    'upgrades from v4 to v5 keeping certificates, notes, goals and skills',
    () async {
      final v4 = storage.database(migrations: appMigrations.take(5).toList());
      final v4Db = await v4.open();
      expect(await v4Db.getVersion(), 5);
      await v4Db.insert('certificates', {
        'title': 'Cloud',
        'issuer': 'Academy',
        'issue_date': '2025-03-14',
        'created_at': 1000,
        'updated_at': 1000,
      });
      await v4Db.insert('notes', {
        'title': 'Idea',
        'body': 'B',
        'note_type': 'idea',
        'created_at': 1000,
        'updated_at': 1000,
      });
      await v4Db.insert('goals', {
        'title': 'Read',
        'status': 'planned',
        'progress': 0,
        'created_at': 1000,
        'updated_at': 1000,
      });
      await v4Db.insert('skills', {
        'name': 'Dart',
        'level': 'beginner',
        'years_of_experience': 0,
        'created_at': 1000,
        'updated_at': 1000,
      });
      await v4.close();

      final v5Db = await storage.database().open();
      expect(await v5Db.getVersion(), 6);
      final tables = await v5Db.query('sqlite_master', columns: ['name']);
      expect(
        tables.map((row) => row['name']),
        containsAll([
          'learning_topics',
          'learning_topics_listing',
          'learning_topics_by_skill',
          'learning_topic_links',
          'learning_topic_tags',
        ]),
      );
      expect((await v5Db.query('certificates')).single['title'], 'Cloud');
      expect((await v5Db.query('notes')).single['title'], 'Idea');
      expect((await v5Db.query('goals')).single['title'], 'Read');
      expect((await v5Db.query('skills')).single['name'], 'Dart');
    },
  );

  group('learning topics constraints', () {
    late Database db;

    Map<String, Object?> topic({
      String priority = 'medium',
      String stage = 'to_learn',
      int favorite = 0,
      int? linkedSkillId,
    }) => {
      'title': 'Dart isolates',
      'priority': priority,
      'stage': stage,
      'is_favorite': favorite,
      'linked_skill_id': linkedSkillId,
      'created_at': 1,
      'updated_at': 1,
    };

    Future<int> skill() => db.insert('skills', {
      'name': 'Dart',
      'level': 'beginner',
      'years_of_experience': 0,
      'created_at': 1,
      'updated_at': 1,
    });

    setUp(() async => db = await storage.database().open());

    test('reject an unknown priority', () async {
      await expectLater(
        db.insert('learning_topics', topic(priority: 'urgent')),
        throwsA(isA<DatabaseException>()),
      );
    });

    test('reject an unknown stage', () async {
      await expectLater(
        db.insert('learning_topics', topic(stage: 'done')),
        throwsA(isA<DatabaseException>()),
      );
    });

    test('reject a favorite flag other than 0 or 1', () async {
      await expectLater(
        db.insert('learning_topics', topic(favorite: 2)),
        throwsA(isA<DatabaseException>()),
      );
    });

    test('reject an empty or whitespace-only link url', () async {
      final topicId = await db.insert('learning_topics', topic());

      await expectLater(
        db.insert('learning_topic_links', {
          'topic_id': topicId,
          'position': 0,
          'url': '',
        }),
        throwsA(isA<DatabaseException>()),
      );
      await expectLater(
        db.insert('learning_topic_links', {
          'topic_id': topicId,
          'position': 0,
          'url': '   ',
        }),
        throwsA(isA<DatabaseException>()),
      );
    });

    test('reject duplicate positions on links and tags', () async {
      final topicId = await db.insert('learning_topics', topic());
      await db.insert('learning_topic_links', {
        'topic_id': topicId,
        'position': 0,
        'url': 'https://dart.dev',
      });
      await expectLater(
        db.insert('learning_topic_links', {
          'topic_id': topicId,
          'position': 0,
          'url': 'https://flutter.dev',
        }),
        throwsA(isA<DatabaseException>()),
      );

      await db.insert('learning_topic_tags', {
        'topic_id': topicId,
        'position': 0,
        'label': 'dart',
      });
      await expectLater(
        db.insert('learning_topic_tags', {
          'topic_id': topicId,
          'position': 0,
          'label': 'async',
        }),
        throwsA(isA<DatabaseException>()),
      );
    });

    test('deleting a topic row cascades to its links and tags', () async {
      final skillId = await skill();
      final topicId = await db.insert(
        'learning_topics',
        topic(stage: 'learned', linkedSkillId: skillId),
      );
      await db.insert('learning_topic_links', {
        'topic_id': topicId,
        'position': 0,
        'url': 'https://dart.dev',
      });
      await db.insert('learning_topic_tags', {
        'topic_id': topicId,
        'position': 0,
        'label': 'dart',
      });

      await db.delete('learning_topics', where: 'id = ?', whereArgs: [topicId]);

      expect(await db.query('learning_topic_links'), isEmpty);
      expect(await db.query('learning_topic_tags'), isEmpty);
      expect(await db.query('skills'), hasLength(1));
    });

    test('deleting a skill row sets linked_skill_id to null', () async {
      final skillId = await skill();
      final topicId = await db.insert(
        'learning_topics',
        topic(stage: 'learned', linkedSkillId: skillId),
      );

      await db.delete('skills', where: 'id = ?', whereArgs: [skillId]);

      final rows = await db.query(
        'learning_topics',
        where: 'id = ?',
        whereArgs: [topicId],
      );
      expect(rows, hasLength(1));
      expect(rows.single['linked_skill_id'], isNull);
    });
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
      migrations: [...appMigrations, _createDummyNext],
    );

    expect(await rows(upgraded), 1);
    expect(
      await (await upgraded.open()).getVersion(),
      appMigrations.length + 1,
    );
  });

  test('refuses a database from a newer version', () async {
    final newer = storage.database(
      migrations: [...appMigrations, _createDummyNext],
    );
    await addRow(newer);
    await newer.close();

    await expectLater(storage.database().open(), throwsA(anything));
    expect(
      await rows(
        storage.database(migrations: [...appMigrations, _createDummyNext]),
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
