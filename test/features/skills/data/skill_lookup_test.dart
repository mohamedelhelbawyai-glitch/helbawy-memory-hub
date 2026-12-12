import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/skills/data/datasources/skill_local_datasource.dart';
import 'package:my_hub/features/skills/data/repositories/skill_lookup_impl.dart';
import 'package:my_hub/features/skills/data/repositories/skill_repository_impl.dart';
import 'package:my_hub/features/skills/domain/entities/skill_draft.dart';
import 'package:my_hub/features/skills/domain/entities/skill_level.dart';
import 'package:my_hub/shared/local_data/data/repositories/startup_cleanup.dart';
import 'package:my_hub/shared/skill_lookup/domain/entities/skill_reference.dart';

import '../../../support/certificate_store.dart';
import '../../../support/skill_fakes.dart';

void main() {
  late CertificateStore store;
  late FakeCertificateLookup certificates;
  late SkillRepositoryImpl repository;

  SkillRepositoryImpl buildRepository() => SkillRepositoryImpl(
    SkillLocalDatasource(store.database),
    certificates,
    StartupCleanup(store.storage.files, store.database),
    store.clock.call,
  );

  setUp(() async {
    store = await CertificateStore.create();
    certificates = FakeCertificateLookup();
    repository = buildRepository();
  });

  SkillLookupImpl lookup() => SkillLookupImpl(repository);

  Future<int> create(
    String name, {
    SkillLevel level = SkillLevel.beginner,
  }) async =>
      value(await repository.create(SkillDraft(name: name, level: level)));

  test('maps id, name and every level of a visible skill without reading certificates', () async {
    final beginner = await create('Dart', level: SkillLevel.beginner);
    final intermediate = await create('SQL', level: SkillLevel.intermediate);
    final advanced = await create('Flutter', level: SkillLevel.advanced);

    expect(
      value(await lookup().findVisible(beginner)),
      SkillReference(
        id: beginner,
        name: 'Dart',
        level: SkillReferenceLevel.beginner,
      ),
    );
    expect(
      value(await lookup().findVisible(intermediate)),
      SkillReference(
        id: intermediate,
        name: 'SQL',
        level: SkillReferenceLevel.intermediate,
      ),
    );
    expect(
      value(await lookup().findVisible(advanced)),
      SkillReference(
        id: advanced,
        name: 'Flutter',
        level: SkillReferenceLevel.advanced,
      ),
    );
    expect(certificates.reads, 0);
  });

  test('returns null when the skill is absent', () async {
    expect(value(await lookup().findVisible(404)), isNull);
  });

  test(
    'returns null while soft-deleted and returns the skill again after restore',
    () async {
      final id = await create('Dart', level: SkillLevel.intermediate);

      value(await repository.delete(id));
      expect(value(await lookup().findVisible(id)), isNull);

      value(await repository.restore(id));
      expect(
        value(await lookup().findVisible(id)),
        SkillReference(
          id: id,
          name: 'Dart',
          level: SkillReferenceLevel.intermediate,
        ),
      );
    },
  );

  test('reflects updated name and level after the skill is edited', () async {
    final id = await create('Dart', level: SkillLevel.beginner);

    value(
      await repository.update(
        id,
        const SkillDraft(name: 'Dart 3', level: SkillLevel.advanced),
        unlinked: const {},
      ),
    );

    expect(
      value(await lookup().findVisible(id)),
      SkillReference(
        id: id,
        name: 'Dart 3',
        level: SkillReferenceLevel.advanced,
      ),
    );
  });

  test('changes fires on create, update, delete and restore', () async {
    var changes = 0;
    final subscription = lookup().changes.listen((_) => changes++);
    addTearDown(subscription.cancel);

    final id = await create('Dart');
    value(
      await repository.update(
        id,
        const SkillDraft(name: 'Dart 3', level: SkillLevel.intermediate),
        unlinked: const {},
      ),
    );
    value(await repository.delete(id));
    value(await repository.restore(id));
    await pumpEventQueue();

    expect(changes, 4);
  });

  test('a damaged database fails as storageUnreadable', () async {
    final id = await create('Kept');
    await store.database.close();
    store.storage.databaseFile.writeAsStringSync('garbage ' * 200);
    await store.reopen();
    repository = buildRepository();

    expect(
      await lookup().findVisible(id),
      failsWith(FailureKind.storageUnreadable),
    );
  });
}
