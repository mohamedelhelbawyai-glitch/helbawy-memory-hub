import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';

import '../../../support/certificate_store.dart';

void main() {
  late CertificateStore store;
  late int id;
  late String path;

  setUp(() async {
    store = await CertificateStore.create();
    id = value(
      await store.repository.create(
        store.draft('kept', attachment: await store.staged('bytes')),
      ),
    );
    path = (await store.certificate(id)).file!.relativePath;
  });

  Future<Map<String, Object?>> row() async =>
      (await (await store.database.open()).query('certificates')).single;

  test('a deleted certificate leaves the list but stays stored', () async {
    final before = await row();
    store.clock.advance(const Duration(minutes: 1));
    var changes = 0;
    final subscription = store.repository.changes.listen((_) => changes++);
    addTearDown(subscription.cancel);

    value(await store.repository.delete(id));
    await store.reopen();

    expect(changes, 1);
    expect(value(await store.repository.list()), isEmpty);
    expect(value(await store.repository.count()), 0);
    expect(await store.repository.find(id), failsWith(FailureKind.notFound));
    expect((await row())['deleted_at'], isNotNull);
    expect((await row())['updated_at'], before['updated_at']);
    expect(store.storage.hubFile(path).existsSync(), isTrue);
  });

  test('a restored certificate is back unchanged', () async {
    final before = await row();
    value(await store.repository.delete(id));
    store.clock.advance(const Duration(minutes: 1));

    value(await store.repository.restore(id));

    expect(value(await store.repository.count()), 1);
    expect(await row(), before);
    expect((await store.certificate(id)).file!.relativePath, path);
  });

  test('failures leave the state unchanged', () async {
    final db = await store.database.open();
    await db.execute(
      'CREATE TRIGGER broken BEFORE UPDATE ON certificates '
      "BEGIN SELECT RAISE(ABORT, 'broken'); END",
    );

    expect(
      await store.repository.delete(id),
      failsWith(FailureKind.saveFailed),
    );
    expect(value(await store.repository.count()), 1);

    await db.execute('DROP TRIGGER broken');
    value(await store.repository.delete(id));
    await db.execute(
      'CREATE TRIGGER broken BEFORE UPDATE ON certificates '
      "BEGIN SELECT RAISE(ABORT, 'broken'); END",
    );
    expect(
      await store.repository.restore(id),
      failsWith(FailureKind.saveFailed),
    );
    expect(value(await store.repository.count()), 0);
  });

  test('nothing to delete or restore gives notFound', () async {
    expect(await store.repository.delete(999), failsWith(FailureKind.notFound));
    expect(await store.repository.restore(id), failsWith(FailureKind.notFound));
  });
}
