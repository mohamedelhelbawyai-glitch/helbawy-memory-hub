import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/certificates/data/datasources/certificate_local_datasource.dart';
import 'package:my_hub/features/certificates/data/repositories/certificate_count_impl.dart';
import 'package:my_hub/features/certificates/data/repositories/certificate_repository_impl.dart';
import 'package:my_hub/features/certificates/domain/entities/certificate.dart';
import 'package:my_hub/features/certificates/domain/entities/certificate_detail.dart';
import 'package:my_hub/features/certificates/domain/entities/certificate_draft.dart';
import 'package:my_hub/features/certificates/domain/entities/certificate_file.dart';
import 'package:my_hub/handlers/database/app_database.dart';
import 'package:my_hub/handlers/file_store_handler.dart';
import 'package:my_hub/shared/local_data/data/repositories/startup_cleanup.dart';

import '../../../support/fakes.dart';
import '../../../support/temp_storage.dart';

class _FailingMove extends FileStore {
  _FailingMove(TempStorage storage, this.error)
    : super(
        supportDirectory: () async => storage.support,
        transientDirectory: () async => storage.transient,
      );

  final FileSystemException error;

  @override
  Future<void> move(String from, String to) async => throw error;
}

void main() {
  late TempStorage storage;
  late AppDatabase database;
  late TestClock clock;
  late CertificateRepositoryImpl repository;

  CertificateRepositoryImpl build(AppDatabase database, [FileStore? files]) =>
      CertificateRepositoryImpl(
        CertificateLocalDatasource(database),
        files ?? storage.files,
        StartupCleanup(files ?? storage.files, database),
        clock.call,
      );

  setUp(() {
    storage = TempStorage();
    database = storage.database();
    clock = TestClock();
    repository = build(database);
  });

  CertificateDraft draft(
    String title, {
    DateTime? issued,
    DraftAttachment attachment = const NoAttachment(),
  }) => CertificateDraft(
    title: title,
    issuer: 'Academy',
    issueDate: issued ?? DateTime(2025, 3, 14),
    attachment: attachment,
  );

  Future<StagedFile> staged([String content = 'bytes']) async {
    final path = await storage.files.stageCopy(
      storage.writeTransient('source', content).path,
      'proof.pdf',
    );
    return StagedFile(
      CertificateFile(
        relativePath: path,
        name: 'proof.pdf',
        kind: CertificateFileKind.pdf,
        sizeBytes: content.length,
      ),
    );
  }

  T value<T>(Result<T> result) => switch (result) {
    Success(:final value) => value,
    Failed(:final failure) => fail('${failure.kind}: ${failure.exception}'),
  };

  Matcher failsWith(FailureKind kind) => isA<Failed<Object?>>().having(
    (failed) => failed.failure.kind,
    'kind',
    kind,
  );

  Future<List<String>> titles() async => [
    for (final certificate in value(await repository.list())) certificate.title,
  ];

  group('favorite', () {
    test('new certificates are not favorites', () async {
      final id = value(await repository.create(draft('Cloud')));

      expect(value(await repository.find(id)).certificate.isFavorite, isFalse);
    });

    test('setFavorite stars it without touching updatedAt', () async {
      final id = value(await repository.create(draft('Cloud')));
      final before = value(await repository.find(id)).certificate;
      clock.advance(const Duration(days: 1));

      value(await repository.setFavorite(id, isFavorite: true));

      final after = value(await repository.find(id)).certificate;
      expect(after.isFavorite, isTrue);
      expect(after.updatedAt, before.updatedAt);
      expect(after.title, before.title);
    });

    test('the star survives a reopen and can be removed', () async {
      final id = value(await repository.create(draft('Cloud')));
      value(await repository.setFavorite(id, isFavorite: true));
      await database.close();
      repository = build(storage.database());
      expect(value(await repository.find(id)).certificate.isFavorite, isTrue);

      value(await repository.setFavorite(id, isFavorite: false));

      expect(value(await repository.find(id)).certificate.isFavorite, isFalse);
    });

    test(
      'starring a deleted or absent certificate fails with notFound',
      () async {
        final id = value(await repository.create(draft('Cloud')));
        value(await repository.delete(id));

        expect(
          await repository.setFavorite(id, isFavorite: true),
          failsWith(FailureKind.notFound),
        );
        expect(
          await repository.setFavorite(999, isFavorite: true),
          failsWith(FailureKind.notFound),
        );
      },
    );

    test('a favorite keeps its star through delete and restore', () async {
      final id = value(await repository.create(draft('Cloud')));
      value(await repository.setFavorite(id, isFavorite: true));
      value(await repository.delete(id));
      value(await repository.restore(id));

      expect(value(await repository.find(id)).certificate.isFavorite, isTrue);
    });
  });

  test('stores every value with its tags and file, across a reopen', () async {
    // The first read runs startup cleanup, which clears staging.
    await repository.count();
    final attachment = await staged();
    final id = value(
      await repository.create(
        CertificateDraft(
          title: 'Cloud',
          issuer: 'Academy',
          issueDate: DateTime(2025, 3, 14),
          expiryDate: DateTime(2028, 3, 14),
          credentialId: 'ABC-123',
          verificationLink: 'https://example.com/c',
          tags: const ['aws', 'cloud'],
          attachment: attachment,
        ),
      ),
    );
    await database.close();
    repository = build(storage.database());

    final detail = value(await repository.find(id));
    final Certificate stored = detail.certificate;

    expect(stored.title, 'Cloud');
    expect(stored.issueDate, DateTime(2025, 3, 14));
    expect(stored.expiryDate, DateTime(2028, 3, 14));
    expect(stored.credentialId, 'ABC-123');
    expect(stored.verificationLink, 'https://example.com/c');
    expect(stored.description, isNull);
    expect(stored.tags, ['aws', 'cloud']);
    expect(stored.createdAt, clock.now);
    expect(stored.updatedAt, clock.now);
    expect(stored.file!.relativePath, startsWith('attachments/'));
    final condition = detail.fileCondition as ReadyFile;
    expect(File(condition.path).readAsStringSync(), 'bytes');
    expect(await (await database.open()).query('file_cleanup'), isEmpty);
  });

  test('orders by issue date, then the most recently added', () async {
    await repository.create(draft('old', issued: DateTime(2020)));
    await repository.create(draft('first', issued: DateTime(2025)));
    clock.advance(const Duration(seconds: 1));
    await repository.create(draft('second', issued: DateTime(2025)));
    await repository.create(draft('new', issued: DateTime(2026)));

    expect(await titles(), ['new', 'second', 'first', 'old']);
    expect(value(await repository.count()), 4);
  });

  test('hides deleted certificates from the list, count and find', () async {
    final id = value(await repository.create(draft('gone')));
    await (await database.open()).update('certificates', {'deleted_at': 1});

    expect(await titles(), isEmpty);
    expect(value(await repository.count()), 0);
    expect(await repository.find(id), failsWith(FailureKind.notFound));
    expect(await repository.find(999), failsWith(FailureKind.notFound));
  });

  test('tells whether the file is absent, ready, missing or damaged', () async {
    final without = value(await repository.create(draft('none')));
    final id = value(
      await repository.create(draft('with', attachment: await staged())),
    );
    Future<CertificateDetail> detail(int id) async =>
        value(await repository.find(id));

    expect((await detail(without)).fileCondition, isA<NoFile>());
    final ready = (await detail(id)).fileCondition as ReadyFile;

    File(ready.path).writeAsStringSync('cut');
    expect((await detail(id)).fileCondition, isA<UnavailableFile>());

    File(ready.path).deleteSync();
    expect((await detail(id)).fileCondition, isA<UnavailableFile>());
  });

  group('a failed save stores nothing and keeps the staged file', () {
    late StagedFile attachment;

    setUp(() async {
      await repository.count();
      attachment = await staged();
    });

    Future<void> expectUntouched() async {
      expect(await titles(), isEmpty);
      expect(
        storage.hubFile(attachment.file.relativePath).existsSync(),
        isTrue,
      );
      expect(await storage.files.hasAttachments(), isFalse);
    }

    Future<void> failOn(String table) async => (await database.open()).execute(
      'CREATE TRIGGER broken BEFORE INSERT ON $table '
      "BEGIN SELECT RAISE(ABORT, 'broken'); END",
    );

    for (final step in ['file_cleanup', 'certificate_files']) {
      test('when writing $step fails', () async {
        await failOn(step);

        final result = await repository.create(
          draft('a', attachment: attachment),
        );

        expect(result, failsWith(FailureKind.saveFailed));
        await expectUntouched();
        expect(await (await database.open()).query('file_cleanup'), isEmpty);
      });
    }

    for (final (code, kind) in [
      (28, FailureKind.storageFull),
      (5, FailureKind.saveFailed),
    ]) {
      test('when moving the file fails with error $code', () async {
        repository = build(
          database,
          _FailingMove(
            storage,
            FileSystemException('move', '', OSError('', code)),
          ),
        );
        await repository.count();
        attachment = await staged();

        final result = await repository.create(
          draft('a', attachment: attachment),
        );

        expect(result, failsWith(kind));
        await expectUntouched();
      });
    }

    test('when the database is full', () async {
      final db = await database.open();
      final pages = (await db.rawQuery('PRAGMA page_count'))
          .single
          .values
          .single;
      await db.rawQuery('PRAGMA max_page_count = $pages');

      final result = await repository.create(
        draft('a', attachment: attachment).copyWith(description: 'x' * 200000),
      );

      expect(result, failsWith(FailureKind.storageFull));
      await expectUntouched();
    });
  });

  for (final damage in ['damaged', 'lost']) {
    test('a $damage database is never listed as empty', () async {
      await repository.create(draft('kept'));
      await database.close();
      if (damage == 'damaged') {
        storage.databaseFile.writeAsStringSync('garbage ' * 200);
      } else {
        storage.databaseFile.deleteSync();
      }
      repository = build(storage.database());

      expect(await repository.list(), failsWith(FailureKind.storageUnreadable));
      expect(
        await repository.count(),
        failsWith(FailureKind.storageUnreadable),
      );
      expect(
        await repository.find(1),
        failsWith(FailureKind.storageUnreadable),
      );
    });
  }

  test('the count is emitted now and after each change', () async {
    final counts = <int>[];
    final subscription = CertificateCountImpl(repository)
        .watch()
        .listen((result) => counts.add(value(result)));
    addTearDown(subscription.cancel);
    Future<void> reaches(int length) async {
      while (counts.length < length) {
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
    }

    await reaches(1);
    await repository.create(draft('a'));
    await reaches(2);

    expect(counts, [0, 1]);
  });
}
