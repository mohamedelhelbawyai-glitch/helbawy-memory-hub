import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/certificates/data/repositories/certificate_lookup_impl.dart';
import 'package:my_hub/features/skills/data/datasources/skill_local_datasource.dart';
import 'package:my_hub/features/skills/data/repositories/skill_count_impl.dart';
import 'package:my_hub/features/skills/data/repositories/skill_repository_impl.dart';
import 'package:my_hub/features/skills/domain/entities/skill_detail.dart';
import 'package:my_hub/features/skills/domain/entities/skill_draft.dart';
import 'package:my_hub/features/skills/domain/entities/skill_level.dart';
import 'package:my_hub/shared/certificate_lookup/domain/entities/certificate_reference.dart';
import 'package:my_hub/shared/certificate_lookup/domain/repositories/certificate_lookup.dart';
import 'package:my_hub/shared/local_data/data/repositories/startup_cleanup.dart';

import '../../../support/certificate_store.dart';
import '../../../support/skill_fakes.dart';

/// Skills and the real certificates share one temporary database.
void main() {
  late CertificateStore store;
  late SkillRepositoryImpl repository;

  SkillRepositoryImpl build({
    CertificateLookup? lookup,
    SkillLocalDatasource? datasource,
  }) => SkillRepositoryImpl(
    datasource ?? SkillLocalDatasource(store.database),
    lookup ?? CertificateLookupImpl(store.repository),
    StartupCleanup(store.storage.files, store.database),
    store.clock.call,
  );

  setUp(() async {
    store = await CertificateStore.create();
    repository = build();
  });

  Future<CertificateReference> certificate(String title) async {
    final id = value(await store.repository.create(store.draft(title)));
    return CertificateReference(id: id, title: title, issuer: 'Academy');
  }

  Future<Map<String, Object?>> skillRow(int id) async =>
      (await (await store.database.open()).query(
        'skills',
        where: 'id = ?',
        whereArgs: [id],
      )).single;

  Future<List<Map<String, Object?>>> table(String name) async =>
      (await store.database.open()).query(name);

  Set<int> linkedIds(SkillDetail detail) => {
    for (final certificate in detail.linkedCertificates) certificate.id,
  };

  group('create', () {
    test(
      'stores every field, tags in order and links, kept after reopen',
      () async {
        final flutterCert = await certificate('Flutter');
        final draft = SkillDraft(
          name: 'Dart',
          category: 'Programming',
          level: SkillLevel.advanced,
          yearsOfExperience: 6,
          lastUsed: DateTime(2026, 5, 1),
          notes: 'Daily',
          tags: const ['mobile', 'web'],
          linkedCertificates: [flutterCert],
        );

        final id = value(await repository.create(draft));
        await store.reopen();
        repository = build();

        final detail = value(await repository.find(id));
        final skill = detail.skill;
        expect(skill.name, 'Dart');
        expect(skill.category, 'Programming');
        expect(skill.level, SkillLevel.advanced);
        expect(skill.yearsOfExperience, 6);
        expect(skill.lastUsed, DateTime(2026, 5, 1));
        expect(skill.notes, 'Daily');
        expect(skill.isFavorite, isFalse);
        expect(skill.tags, ['mobile', 'web']);
        expect(skill.createdAt, store.clock.now);
        expect(skill.updatedAt, store.clock.now);
        expect(detail.linkedCertificates, [flutterCert]);
      },
    );

    test('stores empty category and notes as none', () async {
      final id = value(await repository.create(const SkillDraft(name: 'Go')));

      final skill = value(await repository.find(id)).skill;
      expect(skill.category, isNull);
      expect(skill.notes, isNull);
      expect(skill.lastUsed, isNull);
    });

    test('a failed link insert stores nothing', () async {
      await store.failInserts('skill_certificates');

      final result = await repository.create(
        SkillDraft(name: 'Dart', linkedCertificates: [await certificate('A')]),
      );

      expect(result, failsWith(FailureKind.saveFailed));
      expect(await table('skills'), isEmpty);
      expect(await table('skill_tags'), isEmpty);
    });
  });

  test(
    'list is newest updated first, then higher id, without deleted',
    () async {
      final first = value(await repository.create(const SkillDraft(name: 'A')));
      final second = value(
        await repository.create(const SkillDraft(name: 'B')),
      );
      store.clock.advance(const Duration(minutes: 1));
      final third = value(await repository.create(const SkillDraft(name: 'C')));
      final gone = value(await repository.create(const SkillDraft(name: 'D')));
      value(await repository.delete(gone));

      expect(value(await repository.list()).map((skill) => skill.id), [
        third,
        second,
        first,
      ]);
    },
  );

  group('links to certificates', () {
    test('a deleted certificate hides its link until it is restored', () async {
      final kept = await certificate('Kept');
      final removed = await certificate('Removed');
      final id = value(
        await repository.create(
          SkillDraft(name: 'Dart', linkedCertificates: [kept, removed]),
        ),
      );
      final before = await skillRow(id);

      store.clock.advance(const Duration(minutes: 1));
      value(await store.repository.delete(removed.id));
      expect(linkedIds(value(await repository.find(id))), {kept.id});

      store.clock.advance(const Duration(minutes: 1));
      value(await store.repository.restore(removed.id));
      expect(linkedIds(value(await repository.find(id))), {
        kept.id,
        removed.id,
      });
      expect((await skillRow(id))['updated_at'], before['updated_at']);
    });

    test('a certificate linked to two skills shows on both', () async {
      final shared = await certificate('Shared');
      final dart = value(
        await repository.create(
          SkillDraft(name: 'Dart', linkedCertificates: [shared]),
        ),
      );
      final flutter = value(
        await repository.create(
          SkillDraft(name: 'Flutter', linkedCertificates: [shared]),
        ),
      );

      expect(linkedIds(value(await repository.find(dart))), {shared.id});
      expect(linkedIds(value(await repository.find(flutter))), {shared.id});
    });

    test('a failed certificate read fails find as unreadable', () async {
      final id = value(await repository.create(const SkillDraft(name: 'Go')));
      repository = build(lookup: FakeCertificateLookup()..isUnreadable = true);

      expect(
        await repository.find(id),
        failsWith(FailureKind.storageUnreadable),
      );
    });

    test('a missing skill is not found without reading certificates', () async {
      final lookup = FakeCertificateLookup();
      repository = build(lookup: lookup);

      expect(await repository.find(404), failsWith(FailureKind.notFound));
      expect(lookup.reads, 0);
    });

    test('Skills never writes certificate rows', () async {
      final linked = await certificate('Linked');
      final before = await table('certificates');

      final id = value(
        await repository.create(
          SkillDraft(name: 'Dart', linkedCertificates: [linked]),
        ),
      );
      final opening = SkillDraft.of(value(await repository.find(id)));
      value(
        await repository.update(
          id,
          opening.withoutLinkedCertificate(linked.id),
          unlinked: {linked.id},
        ),
      );
      value(await repository.setFavorite(id, isFavorite: true));
      value(await repository.delete(id));
      value(await repository.restore(id));

      expect(await table('certificates'), before);
    });
  });

  group('update', () {
    test(
      'sets fields, tags and updatedAt and keeps createdAt and favorite',
      () async {
        final id = value(
          await repository.create(
            const SkillDraft(name: 'Dart', tags: ['old']),
          ),
        );
        value(await repository.setFavorite(id, isFavorite: true));
        final created = await skillRow(id);
        store.clock.advance(const Duration(minutes: 5));

        value(
          await repository.update(
            id,
            const SkillDraft(
              name: 'Dart 3',
              category: 'Languages',
              level: SkillLevel.advanced,
              yearsOfExperience: 4,
              tags: ['b', 'a'],
            ),
            unlinked: const {},
          ),
        );

        final skill = value(await repository.find(id)).skill;
        expect(skill.name, 'Dart 3');
        expect(skill.category, 'Languages');
        expect(skill.level, SkillLevel.advanced);
        expect(skill.yearsOfExperience, 4);
        expect(skill.tags, ['b', 'a']);
        expect(skill.isFavorite, isTrue);
        expect(skill.updatedAt, store.clock.now);
        expect((await skillRow(id))['created_at'], created['created_at']);
      },
    );

    test('removes only unlinked links and keeps hidden ones', () async {
      final removed = await certificate('Removed');
      final kept = await certificate('Kept');
      final hidden = await certificate('Hidden');
      final added = await certificate('Added');
      final id = value(
        await repository.create(
          SkillDraft(name: 'Dart', linkedCertificates: [removed, kept, hidden]),
        ),
      );
      value(await store.repository.delete(hidden.id));
      final opening = SkillDraft.of(value(await repository.find(id)));
      final edited = opening
          .withoutLinkedCertificate(removed.id)
          .withLinkedCertificates([kept, added]);

      value(
        await repository.update(
          id,
          edited,
          unlinked: edited.unlinkedSince(opening),
        ),
      );
      value(await store.repository.restore(hidden.id));

      expect(linkedIds(value(await repository.find(id))), {
        kept.id,
        hidden.id,
        added.id,
      });
    });

    test('a deleted skill is notFound', () async {
      final id = value(await repository.create(const SkillDraft(name: 'Go')));
      value(await repository.delete(id));

      expect(
        await repository.update(
          id,
          const SkillDraft(name: 'Go'),
          unlinked: const {},
        ),
        failsWith(FailureKind.notFound),
      );
    });
  });

  test('setFavorite keeps updatedAt', () async {
    final id = value(await repository.create(const SkillDraft(name: 'Go')));
    final before = await skillRow(id);
    store.clock.advance(const Duration(minutes: 1));

    value(await repository.setFavorite(id, isFavorite: true));

    final after = await skillRow(id);
    expect(after['is_favorite'], 1);
    expect(after['updated_at'], before['updated_at']);
  });

  group('delete and restore', () {
    test(
      'a deleted skill leaves list, count and find, keeping its rows',
      () async {
        final linked = await certificate('Linked');
        final id = value(
          await repository.create(
            SkillDraft(
              name: 'Dart',
              tags: const ['mobile'],
              linkedCertificates: [linked],
            ),
          ),
        );

        value(await repository.delete(id));

        expect(value(await repository.list()), isEmpty);
        expect(value(await repository.count()), 0);
        expect(await repository.find(id), failsWith(FailureKind.notFound));
        expect(await table('skill_tags'), hasLength(1));
        expect(await table('skill_certificates'), hasLength(1));
      },
    );

    test('restore brings every value and link back unchanged', () async {
      final linked = await certificate('Linked');
      final id = value(
        await repository.create(
          SkillDraft(
            name: 'Dart',
            tags: const ['mobile'],
            linkedCertificates: [linked],
          ),
        ),
      );
      final before = value(await repository.find(id));
      final row = await skillRow(id);
      value(await repository.delete(id));
      store.clock.advance(const Duration(minutes: 1));

      value(await repository.restore(id));

      final after = value(await repository.find(id));
      expect(after.skill, before.skill);
      expect(after.linkedCertificates, before.linkedCertificates);
      expect(await skillRow(id), row);
    });

    test('nothing to favorite, delete or restore gives notFound', () async {
      final id = value(await repository.create(const SkillDraft(name: 'Go')));

      expect(
        await repository.setFavorite(999, isFavorite: true),
        failsWith(FailureKind.notFound),
      );
      expect(await repository.delete(999), failsWith(FailureKind.notFound));
      expect(await repository.restore(id), failsWith(FailureKind.notFound));
    });
  });

  group('failures', () {
    test(
      'SQLITE_FULL and ENOSPC are storageFull, other write errors saveFailed',
      () async {
        final db = await store.database.open();
        final pages = (await db.rawQuery('PRAGMA page_count'))
            .single
            .values
            .single;
        await db.rawQuery('PRAGMA max_page_count = $pages');

        expect(
          await repository.create(
            SkillDraft(name: 'Huge', notes: 'x' * 200000),
          ),
          failsWith(FailureKind.storageFull),
        );

        await db.rawQuery('PRAGMA max_page_count = 1073741823');
        await store.failInserts('skills');
        expect(
          await repository.create(const SkillDraft(name: 'Fail')),
          failsWith(FailureKind.saveFailed),
        );

        final fullDisk = build(datasource: _FullDiskDatasource(store.database));
        expect(
          await fullDisk.create(const SkillDraft(name: 'Disk')),
          failsWith(FailureKind.storageFull),
        );
      },
    );

    test('a damaged database maps reads to storageUnreadable', () async {
      await repository.create(const SkillDraft(name: 'Kept'));
      await store.database.close();
      store.storage.databaseFile.writeAsStringSync('garbage ' * 200);
      await store.reopen();
      repository = build();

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
  });

  test(
    'changes fires on skill writes and certificate delete and restore',
    () async {
      var changes = 0;
      final subscription = repository.changes.listen((_) => changes++);
      addTearDown(subscription.cancel);
      final linked = await certificate('Linked');
      await pumpEventQueue();
      changes = 0;

      final id = value(await repository.create(const SkillDraft(name: 'Go')));
      value(
        await repository.update(
          id,
          const SkillDraft(name: 'Go 2'),
          unlinked: const {},
        ),
      );
      value(await repository.setFavorite(id, isFavorite: true));
      value(await repository.delete(id));
      value(await repository.restore(id));
      value(await store.repository.delete(linked.id));
      value(await store.repository.restore(linked.id));
      await pumpEventQueue();

      expect(changes, 7);
    },
  );

  test('changes stops listening to certificates when cancelled', () async {
    final lookup = FakeCertificateLookup();
    repository = build(lookup: lookup);
    var changes = 0;
    final subscription = repository.changes.listen((_) => changes++);

    await subscription.cancel();
    lookup.notifyChanged();
    await pumpEventQueue();

    expect(changes, 0);
  });

  group('SkillCountImpl', () {
    test('emits the count now and after each change', () async {
      final counts = <int>[];
      final subscription = SkillCountImpl(repository)
          .watch()
          .listen((result) => counts.add(value(result)));
      addTearDown(subscription.cancel);
      Future<void> reaches(int length) async {
        while (counts.length < length) {
          await Future<void>.delayed(const Duration(milliseconds: 5));
        }
      }

      await reaches(1);
      final id = value(await repository.create(const SkillDraft(name: 'Go')));
      await reaches(2);
      await repository.delete(id);
      await reaches(3);
      await repository.restore(id);
      await reaches(4);

      expect(counts, [0, 1, 0, 1]);
    });

    test('drops a read overtaken by a newer one', () async {
      final skills = FakeSkillRepository()..holdReads = Completer();
      final counts = <int>[];
      final subscription = SkillCountImpl(skills)
          .watch()
          .listen((result) => counts.add(value(result)));
      addTearDown(subscription.cancel);
      await pumpEventQueue();

      skills.items.add(aSkill());
      skills.notifyChanged();
      await pumpEventQueue();
      skills.holdReads!.complete();
      await pumpEventQueue();

      expect(counts, [1]);
    });
  });
}

final class _FullDiskDatasource extends SkillLocalDatasource {
  _FullDiskDatasource(super.database);

  @override
  Future<int> insert(SkillDraft draft, {required DateTime now}) =>
      throw const FileSystemException('full', 'db', OSError('No space', 28));
}
