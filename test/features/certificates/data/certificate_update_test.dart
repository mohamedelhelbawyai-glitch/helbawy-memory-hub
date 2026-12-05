import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/certificates/domain/entities/certificate_detail.dart';
import 'package:my_hub/features/certificates/domain/entities/certificate_draft.dart';

import '../../../support/certificate_store.dart';

void main() {
  late CertificateStore store;
  setUp(() async => store = await CertificateStore.create());

  Future<(int, String)> stored() async {
    final id = value(
      await store.repository.create(
        store.draft('old', attachment: await store.staged('first')),
      ),
    );
    return (id, (await store.certificate(id)).file!.relativePath);
  }

  test('stores fields, tags and the time of the change', () async {
    final (id, path) = await stored();
    final created = store.clock.now;
    store.clock.advance(const Duration(days: 1));
    final kept = (await store.certificate(id)).file!;

    value(
      await store.repository.update(
        id,
        store
            .draft('new', attachment: StoredAttachment(kept))
            .copyWith(tags: ['b', 'a'], description: 'text'),
      ),
    );
    await store.reopen();

    final certificate = await store.certificate(id);
    expect(certificate.title, 'new');
    expect(certificate.tags, ['b', 'a']);
    expect(certificate.description, 'text');
    expect(certificate.createdAt, created);
    expect(certificate.updatedAt, store.clock.now);
    expect(certificate.file!.relativePath, path);
    expect(store.storage.hubFile(path).existsSync(), isTrue);
  });

  test('a replaced file deletes the old one after the save', () async {
    final (id, old) = await stored();

    value(
      await store.repository.update(
        id,
        store.draft('new', attachment: await store.staged('second')),
      ),
    );

    final file = (await store.certificate(id)).file!;
    expect(
      store.storage.hubFile(file.relativePath).readAsStringSync(),
      'second',
    );
    expect(store.storage.hubFile(old).existsSync(), isFalse);
    expect(await store.listedForCleanup(), isEmpty);
  });

  test('a removed file is deleted after the save', () async {
    final (id, old) = await stored();

    value(await store.repository.update(id, store.draft('new')));

    expect((await store.certificate(id)).file, isNull);
    expect(store.storage.hubFile(old).existsSync(), isFalse);
    expect(await store.listedForCleanup(), isEmpty);
  });

  for (final table in [
    'file_cleanup',
    'certificate_tags',
    'certificate_files',
  ]) {
    test('a failure writing $table keeps the old file and row', () async {
      final (id, old) = await stored();
      final attachment = await store.staged('second');
      await store.failInserts(table);

      final result = await store.repository.update(
        id,
        store.draft('new', attachment: attachment).copyWith(tags: ['t']),
      );

      expect(result, failsWith(FailureKind.saveFailed));
      final certificate = await store.certificate(id);
      expect(certificate.title, 'old');
      expect(certificate.file!.relativePath, old);
      expect(store.storage.hubFile(old).existsSync(), isTrue);
      expect(
        store.storage.hubFile(attachment.file.relativePath).existsSync(),
        isTrue,
      );
      expect(await store.listedForCleanup(), isEmpty);
    });
  }

  test('a failed move keeps the old file and row', () async {
    final (id, old) = await stored();
    store.breakMoves(const FileSystemException('move', '', OSError('', 28)));
    await store.repository.count();
    final attachment = await store.staged('second');

    final result = await store.repository.update(
      id,
      store.draft('new', attachment: attachment),
    );

    expect(result, failsWith(FailureKind.storageFull));
    expect((await store.certificate(id)).title, 'old');
    expect(store.storage.hubFile(old).existsSync(), isTrue);
    expect(
      store.storage.hubFile(attachment.file.relativePath).existsSync(),
      isTrue,
    );
  });

  for (final damage in ['missing', 'damaged']) {
    for (final replaced in [true, false]) {
      final action = replaced ? 'replaced' : 'removed';
      test('a $damage file can be $action', () async {
        final (id, old) = await stored();
        final file = store.storage.hubFile(old);
        damage == 'missing' ? file.deleteSync() : file.writeAsStringSync('?');

        value(
          await store.repository.update(
            id,
            store.draft(
              'new',
              attachment: replaced
                  ? await store.staged('second')
                  : const NoAttachment(),
            ),
          ),
        );

        final detail = value(await store.repository.find(id));
        expect(
          detail.fileCondition,
          replaced ? isA<ReadyFile>() : isA<NoFile>(),
        );
        expect(file.existsSync(), isFalse);
      });
    }
  }

  test('a deleted or absent certificate gives notFound', () async {
    final (id, old) = await stored();
    await (await store.database.open()).update('certificates', {
      'deleted_at': 1,
    });
    final attachment = await store.staged('second');

    for (final target in [id, 999]) {
      expect(
        await store.repository.update(
          target,
          store.draft('new', attachment: attachment),
        ),
        failsWith(FailureKind.notFound),
      );
    }
    expect(store.storage.hubFile(old).existsSync(), isTrue);
    expect(
      store.storage.hubFile(attachment.file.relativePath).existsSync(),
      isTrue,
    );
  });
}
