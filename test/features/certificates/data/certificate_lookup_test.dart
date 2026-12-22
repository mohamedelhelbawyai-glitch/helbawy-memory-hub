import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/certificates/data/repositories/certificate_lookup_impl.dart';
import 'package:my_hub/shared/certificate_lookup/domain/entities/certificate_reference.dart';

import '../../../support/certificate_store.dart';

void main() {
  late CertificateStore store;

  setUp(() async => store = await CertificateStore.create());

  CertificateLookupImpl lookup() => CertificateLookupImpl(store.repository);

  Future<int> create(String title) async =>
      value(await store.repository.create(store.draft(title)));

  test('lists the id, title and issuer of each visible certificate', () async {
    final cloud = await create('Cloud');
    final data = await create('Data');

    expect(
      value(await lookup().listVisible()),
      unorderedEquals([
        CertificateReference(id: cloud, title: 'Cloud', issuer: 'Academy'),
        CertificateReference(id: data, title: 'Data', issuer: 'Academy'),
      ]),
    );
  });

  test('a deleted certificate is absent and is back after restore', () async {
    final kept = await create('Kept');
    final deleted = await create('Deleted');

    value(await store.repository.delete(deleted));
    expect(value(await lookup().listVisible()).map((it) => it.id), [kept]);

    value(await store.repository.restore(deleted));
    expect(
      value(await lookup().listVisible()).map((it) => it.id),
      unorderedEquals([kept, deleted]),
    );
  });

  test('changes fires on create, delete and restore', () async {
    var changes = 0;
    final subscription = lookup().changes.listen((_) => changes++);
    addTearDown(subscription.cancel);

    final id = await create('Cloud');
    value(await store.repository.delete(id));
    value(await store.repository.restore(id));
    await pumpEventQueue();

    expect(changes, 3);
  });

  test('a damaged database is a failure, never an empty list', () async {
    await create('Kept');
    await store.database.close();
    store.storage.databaseFile.writeAsStringSync('garbage ' * 200);
    await store.reopen();

    expect(
      await lookup().listVisible(),
      failsWith(FailureKind.storageUnreadable),
    );
  });
}
