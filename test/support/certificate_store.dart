import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/certificates/data/datasources/certificate_local_datasource.dart';
import 'package:my_hub/features/certificates/data/repositories/certificate_repository_impl.dart';
import 'package:my_hub/features/certificates/domain/entities/certificate.dart';
import 'package:my_hub/features/certificates/domain/entities/certificate_draft.dart';
import 'package:my_hub/features/certificates/domain/entities/certificate_file.dart';
import 'package:my_hub/handlers/database/app_database.dart';
import 'package:my_hub/handlers/file_store_handler.dart';
import 'package:my_hub/shared/local_data/data/repositories/startup_cleanup.dart';

import 'fakes.dart';
import 'temp_storage.dart';

T value<T>(Result<T> result) => switch (result) {
  Success(:final value) => value,
  Failed(:final failure) => fail('${failure.kind}: ${failure.exception}'),
};

Matcher failsWith(FailureKind kind) => isA<Failed<Object?>>().having(
  (failed) => failed.failure.kind,
  'kind',
  kind,
);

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

/// The real certificate repository on temporary files.
class CertificateStore {
  CertificateStore._() {
    database = storage.database();
    repository = _build(storage.files);
  }

  static Future<CertificateStore> create() async {
    final store = CertificateStore._();
    // The first read runs startup cleanup, which clears staging.
    await store.repository.count();
    return store;
  }

  final storage = TempStorage();
  final clock = TestClock();
  late AppDatabase database;
  late CertificateRepositoryImpl repository;

  CertificateRepositoryImpl _build(FileStore files) =>
      CertificateRepositoryImpl(
        CertificateLocalDatasource(database),
        files,
        StartupCleanup(files, database),
        clock.call,
      );

  Future<void> reopen() async {
    await database.close();
    database = storage.database();
    repository = _build(storage.files);
  }

  void breakMoves(FileSystemException error) =>
      repository = _build(_FailingMove(storage, error));

  CertificateDraft draft(
    String title, {
    DraftAttachment attachment = const NoAttachment(),
  }) => CertificateDraft(
    title: title,
    issuer: 'Academy',
    issueDate: DateTime(2025, 3, 14),
    attachment: attachment,
  );

  Future<StagedFile> staged(String content) async {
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

  Future<Certificate> certificate(int id) async =>
      value(await repository.find(id)).certificate;

  Future<List<Object?>> listedForCleanup() async =>
      (await database.open()).query('file_cleanup');

  Future<void> failInserts(String table) async =>
      (await database.open()).execute(
        'CREATE TRIGGER broken BEFORE INSERT ON $table '
        "BEGIN SELECT RAISE(ABORT, 'broken'); END",
      );
}
