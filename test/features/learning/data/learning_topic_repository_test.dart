import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/learning/data/datasources/learning_topic_local_datasource.dart';
import 'package:my_hub/features/learning/data/repositories/learning_count_impl.dart';
import 'package:my_hub/features/learning/data/repositories/learning_topic_repository_impl.dart';
import 'package:my_hub/features/learning/domain/entities/learning_link_draft.dart';
import 'package:my_hub/features/learning/domain/entities/learning_priority.dart';
import 'package:my_hub/features/learning/domain/entities/learning_stage.dart';
import 'package:my_hub/features/learning/domain/entities/learning_topic_draft.dart';
import 'package:my_hub/features/skills/data/datasources/skill_local_datasource.dart';
import 'package:my_hub/features/skills/data/repositories/skill_lookup_impl.dart';
import 'package:my_hub/features/skills/data/repositories/skill_repository_impl.dart';
import 'package:my_hub/features/skills/domain/entities/skill_draft.dart';
import 'package:my_hub/features/skills/domain/entities/skill_level.dart';
import 'package:my_hub/shared/local_data/data/repositories/startup_cleanup.dart';
import 'package:my_hub/shared/skill_lookup/domain/entities/skill_reference.dart';
import 'package:my_hub/shared/skill_lookup/domain/repositories/skill_lookup.dart';

import '../../../support/certificate_store.dart';
import '../../../support/learning_fakes.dart';
import '../../../support/skill_fakes.dart';

/// Learning topics and real skills share one temporary database.
void main() {
  late CertificateStore store;
  late SkillRepositoryImpl skills;
  late LearningTopicRepositoryImpl repository;

  SkillRepositoryImpl buildSkills() => SkillRepositoryImpl(
    SkillLocalDatasource(store.database),
    FakeCertificateLookup(),
    StartupCleanup(store.storage.files, store.database),
    store.clock.call,
  );

  LearningTopicRepositoryImpl build({
    SkillLookup? lookup,
    LearningTopicLocalDatasource? datasource,
  }) => LearningTopicRepositoryImpl(
    datasource ?? LearningTopicLocalDatasource(store.database),
    lookup ?? SkillLookupImpl(skills),
    StartupCleanup(store.storage.files, store.database),
    store.clock.call,
  );

  setUp(() async {
    store = await CertificateStore.create();
    skills = buildSkills();
    repository = build();
  });

  Future<int> createSkill(
    String name, {
    SkillLevel level = SkillLevel.beginner,
  }) async => value(await skills.create(SkillDraft(name: name, level: level)));

  Future<Map<String, Object?>> topicRow(int id) async =>
      (await (await store.database.open()).query(
        'learning_topics',
        where: 'id = ?',
        whereArgs: [id],
      )).single;

  Future<List<Map<String, Object?>>> table(String name) async =>
      (await store.database.open()).query(name);

  group('create', () {
    test(
      'stores under To learn with links and tags in order, kept after reopen',
      () async {
        final draft = LearningTopicDraft(
          title: 'Dart isolates',
          source: 'Official docs',
          whatToCover: 'Spawn and SendPort',
          links: const [
            LearningLinkDraft(
              key: 0,
              url: 'https://dart.dev/language/concurrency',
            ),
            LearningLinkDraft(key: 1, url: 'http://example.com/guide'),
          ],
          priority: LearningPriority.high,
          reviewOn: DateTime(2026, 6, 15),
          stage: LearningStage.learned, // Ignored on create: always To learn.
          tags: const ['dart', 'async'],
        );

        final id = value(await repository.create(draft));
        await store.reopen();
        skills = buildSkills();
        repository = build();

        final detail = value(await repository.find(id));
        final topic = detail.topic;
        expect(topic.title, 'Dart isolates');
        expect(topic.source, 'Official docs');
        expect(topic.whatToCover, 'Spawn and SendPort');
        expect(topic.resourceLinks, [
          'https://dart.dev/language/concurrency',
          'http://example.com/guide',
        ]);
        expect(topic.priority, LearningPriority.high);
        expect(topic.reviewOn, DateTime(2026, 6, 15));
        expect(topic.stage, LearningStage.toLearn);
        expect(topic.stageChangedAt, isNull);
        expect(topic.learningNotes, isNull);
        expect(topic.linkedSkillId, isNull);
        expect(topic.isFavorite, isFalse);
        expect(topic.tags, ['dart', 'async']);
        expect(topic.createdAt, store.clock.now);
        expect(topic.updatedAt, store.clock.now);
        expect(detail.linkedSkill, isNull);
      },
    );

    test('stores empty source and whatToCover as null', () async {
      final id = value(
        await repository.create(const LearningTopicDraft(title: 'SQL')),
      );

      final topic = value(await repository.find(id)).topic;
      expect(topic.source, isNull);
      expect(topic.whatToCover, isNull);
      expect(topic.resourceLinks, isEmpty);
      expect(topic.reviewOn, isNull);
    });

    test('a failed link insert stores nothing', () async {
      await store.failInserts('learning_topic_links');

      final result = await repository.create(
        const LearningTopicDraft(
          title: 'Dart',
          links: [LearningLinkDraft(key: 0, url: 'https://dart.dev')],
          tags: ['dart'],
        ),
      );

      expect(result, failsWith(FailureKind.saveFailed));
      expect(await table('learning_topics'), isEmpty);
      expect(await table('learning_topic_tags'), isEmpty);
    });
  });

  test(
    'list is newest updated first, then higher id, without deleted',
    () async {
      final first = value(
        await repository.create(const LearningTopicDraft(title: 'A')),
      );
      final second = value(
        await repository.create(const LearningTopicDraft(title: 'B')),
      );
      store.clock.advance(const Duration(minutes: 1));
      final third = value(
        await repository.create(const LearningTopicDraft(title: 'C')),
      );
      final gone = value(
        await repository.create(const LearningTopicDraft(title: 'D')),
      );
      value(await repository.delete(gone));

      expect(value(await repository.list()).map((topic) => topic.id), [
        third,
        second,
        first,
      ]);
    },
  );

  group('update', () {
    test('replaces editable fields, links and tags; updates stageChangedAt iff stage changed; preserves notes, linkedSkillId, favorite and createdAt', () async {
      final skillId = await createSkill('Dart');
      final id = value(
        await repository.create(
          const LearningTopicDraft(
            title: 'Dart',
            links: [LearningLinkDraft(key: 0, url: 'https://old.example.com')],
            tags: ['old'],
          ),
        ),
      );
      value(await repository.updateLearningNotes(id, 'Kept notes'));
      value(await repository.setLinkedSkill(id, skillId: skillId));
      value(await repository.setFavorite(id, isFavorite: true));
      final created = await topicRow(id);

      // Update without changing stage: stageChangedAt stays null.
      store.clock.advance(const Duration(minutes: 5));
      value(
        await repository.update(
          id,
          LearningTopicDraft(
            title: 'Dart 3',
            source: 'Docs',
            whatToCover: 'Patterns',
            links: const [
              LearningLinkDraft(key: 0, url: 'https://dart.dev'),
              LearningLinkDraft(key: 1, url: 'http://example.com'),
            ],
            priority: LearningPriority.high,
            reviewOn: DateTime(2026, 7, 1),
            stage: LearningStage.toLearn,
            tags: const ['b', 'a'],
          ),
        ),
      );

      var topic = value(await repository.find(id)).topic;
      expect(topic.title, 'Dart 3');
      expect(topic.source, 'Docs');
      expect(topic.whatToCover, 'Patterns');
      expect(topic.resourceLinks, ['https://dart.dev', 'http://example.com']);
      expect(topic.priority, LearningPriority.high);
      expect(topic.reviewOn, DateTime(2026, 7, 1));
      expect(topic.stage, LearningStage.toLearn);
      expect(topic.stageChangedAt, isNull);
      expect(topic.learningNotes, 'Kept notes');
      expect(topic.linkedSkillId, skillId);
      expect(topic.isFavorite, isTrue);
      expect(topic.tags, ['b', 'a']);
      expect(topic.updatedAt, store.clock.now);
      expect((await topicRow(id))['created_at'], created['created_at']);

      // Update changing stage: stageChangedAt becomes now.
      store.clock.advance(const Duration(minutes: 5));
      final stageChangeTime = store.clock.now;
      value(
        await repository.update(
          id,
          const LearningTopicDraft(
            title: 'Dart 3',
            stage: LearningStage.learned,
          ),
        ),
      );
      topic = value(await repository.find(id)).topic;
      expect(topic.stage, LearningStage.learned);
      expect(topic.stageChangedAt, stageChangeTime);

      // Subsequent update keeping Learned preserves stageChangedAt.
      store.clock.advance(const Duration(minutes: 5));
      value(
        await repository.update(
          id,
          const LearningTopicDraft(
            title: 'Dart 3.5',
            stage: LearningStage.learned,
          ),
        ),
      );
      topic = value(await repository.find(id)).topic;
      expect(topic.stageChangedAt, stageChangeTime);
      expect(topic.updatedAt, store.clock.now);
    });

    test('a deleted topic returns notFound', () async {
      final id = value(
        await repository.create(const LearningTopicDraft(title: 'Go')),
      );
      value(await repository.delete(id));

      expect(
        await repository.update(id, const LearningTopicDraft(title: 'Go 2')),
        failsWith(FailureKind.notFound),
      );
    });
  });

  group('progress writes', () {
    test('updateStage sets stageChangedAt and updatedAt on change, and is a no-op on same stage', () async {
      final id = value(
        await repository.create(const LearningTopicDraft(title: 'Dart')),
      );
      final initial = await topicRow(id);

      store.clock.advance(const Duration(minutes: 1));
      value(await repository.updateStage(id, LearningStage.toLearn));
      expect(await topicRow(id), initial);

      store.clock.advance(const Duration(minutes: 2));
      final changedAt = store.clock.now;
      value(await repository.updateStage(id, LearningStage.learning));
      final updated = value(await repository.find(id)).topic;
      expect(updated.stage, LearningStage.learning);
      expect(updated.stageChangedAt, changedAt);
      expect(updated.updatedAt, changedAt);

      store.clock.advance(const Duration(minutes: 3));
      value(await repository.updateStage(id, LearningStage.learning));
      final unchanged = value(await repository.find(id)).topic;
      expect(unchanged.stageChangedAt, changedAt);
      expect(unchanged.updatedAt, changedAt);
    });

    test('updateLearningNotes stores trimmed text or null when empty and sets updatedAt', () async {
      final id = value(
        await repository.create(const LearningTopicDraft(title: 'Dart')),
      );

      store.clock.advance(const Duration(minutes: 1));
      value(await repository.updateLearningNotes(id, '  First note  '));
      var topic = value(await repository.find(id)).topic;
      expect(topic.learningNotes, 'First note');
      expect(topic.updatedAt, store.clock.now);

      store.clock.advance(const Duration(minutes: 1));
      value(await repository.updateLearningNotes(id, '   '));
      topic = value(await repository.find(id)).topic;
      expect(topic.learningNotes, isNull);
      expect(topic.updatedAt, store.clock.now);
    });

    test('setLinkedSkill sets linked_skill_id and updatedAt', () async {
      final skillId = await createSkill('Dart');
      final id = value(
        await repository.create(const LearningTopicDraft(title: 'Dart')),
      );

      store.clock.advance(const Duration(minutes: 1));
      value(await repository.setLinkedSkill(id, skillId: skillId));

      final topic = value(await repository.find(id)).topic;
      expect(topic.linkedSkillId, skillId);
      expect(topic.updatedAt, store.clock.now);
    });

    test('setFavorite keeps updatedAt', () async {
      final id = value(
        await repository.create(const LearningTopicDraft(title: 'Go')),
      );
      final before = await topicRow(id);
      store.clock.advance(const Duration(minutes: 1));

      value(await repository.setFavorite(id, isFavorite: true));

      final after = await topicRow(id);
      expect(after['is_favorite'], 1);
      expect(after['updated_at'], before['updated_at']);
    });
  });

  group('linked skill lifecycle', () {
    test('find resolves live skill name/level, hides soft-deleted skill without touching updatedAt, restores on Undo, and keeps link when moving back from Learned', () async {
      final skillId = await createSkill('Dart', level: SkillLevel.beginner);
      final id = value(
        await repository.create(const LearningTopicDraft(title: 'Dart')),
      );
      value(await repository.updateStage(id, LearningStage.learned));
      value(await repository.setLinkedSkill(id, skillId: skillId));
      final before = await topicRow(id);

      var detail = value(await repository.find(id));
      expect(
        detail.linkedSkill,
        SkillReference(
          id: skillId,
          name: 'Dart',
          level: SkillReferenceLevel.beginner,
        ),
      );

      // Skill edited → topic detail reflects updated name and level.
      store.clock.advance(const Duration(minutes: 1));
      value(
        await skills.update(
          skillId,
          const SkillDraft(name: 'Dart 3', level: SkillLevel.advanced),
          unlinked: const {},
        ),
      );
      detail = value(await repository.find(id));
      expect(
        detail.linkedSkill,
        SkillReference(
          id: skillId,
          name: 'Dart 3',
          level: SkillReferenceLevel.advanced,
        ),
      );

      // Skill soft-deleted → link hidden without touching topic updated_at.
      store.clock.advance(const Duration(minutes: 1));
      value(await skills.delete(skillId));
      detail = value(await repository.find(id));
      expect(detail.linkedSkill, isNull);
      expect(detail.topic.linkedSkillId, skillId);
      expect((await topicRow(id))['updated_at'], before['updated_at']);

      // Skill restored via Undo → link reappears.
      store.clock.advance(const Duration(minutes: 1));
      value(await skills.restore(skillId));
      detail = value(await repository.find(id));
      expect(
        detail.linkedSkill,
        SkillReference(
          id: skillId,
          name: 'Dart 3',
          level: SkillReferenceLevel.advanced,
        ),
      );

      // Moving topic back from Learned keeps linkedSkillId and visible link.
      value(await repository.updateStage(id, LearningStage.learning));
      detail = value(await repository.find(id));
      expect(detail.topic.stage, LearningStage.learning);
      expect(detail.topic.linkedSkillId, skillId);
      expect(detail.linkedSkill?.id, skillId);
    });

    test('a missing topic is notFound without reading SkillLookup', () async {
      final lookup = FakeSkillLookup();
      repository = build(lookup: lookup);

      expect(await repository.find(404), failsWith(FailureKind.notFound));
      expect(lookup.reads, 0);
    });

    test('a failed SkillLookup read fails find as storageUnreadable', () async {
      final skillId = await createSkill('Dart');
      final id = value(
        await repository.create(const LearningTopicDraft(title: 'Dart')),
      );
      value(await repository.setLinkedSkill(id, skillId: skillId));
      repository = build(lookup: FakeSkillLookup()..isUnreadable = true);

      expect(
        await repository.find(id),
        failsWith(FailureKind.storageUnreadable),
      );
    });

    test('Learning never writes skills rows', () async {
      final skillId = await createSkill('Dart');
      final before = await table('skills');

      final id = value(
        await repository.create(const LearningTopicDraft(title: 'Dart')),
      );
      value(await repository.updateStage(id, LearningStage.learned));
      value(await repository.setLinkedSkill(id, skillId: skillId));
      value(await repository.updateLearningNotes(id, 'Notes'));
      value(await repository.setFavorite(id, isFavorite: true));
      value(await repository.delete(id));
      value(await repository.restore(id));

      expect(await table('skills'), before);
    });
  });

  group('delete and restore', () {
    test('delete hides topic from list, count and find while keeping links, tags, notes and skill link; restore brings all back unchanged', () async {
      final skillId = await createSkill('Dart');
      final id = value(
        await repository.create(
          const LearningTopicDraft(
            title: 'Dart',
            links: [LearningLinkDraft(key: 0, url: 'https://dart.dev')],
            tags: ['dart'],
          ),
        ),
      );
      value(await repository.updateStage(id, LearningStage.learned));
      value(await repository.updateLearningNotes(id, 'Key takeaways'));
      value(await repository.setLinkedSkill(id, skillId: skillId));
      value(await repository.setFavorite(id, isFavorite: true));
      final before = value(await repository.find(id));
      final row = await topicRow(id);

      value(await repository.delete(id));

      expect(value(await repository.list()), isEmpty);
      expect(value(await repository.count()), 0);
      expect(await repository.find(id), failsWith(FailureKind.notFound));
      expect(await table('learning_topic_links'), hasLength(1));
      expect(await table('learning_topic_tags'), hasLength(1));

      store.clock.advance(const Duration(minutes: 1));
      value(await repository.restore(id));

      final after = value(await repository.find(id));
      expect(after, before);
      expect(await topicRow(id), row);
    });

    test('missing or non-matching writes return notFound', () async {
      final id = value(
        await repository.create(const LearningTopicDraft(title: 'Go')),
      );

      expect(
        await repository.updateStage(999, LearningStage.learning),
        failsWith(FailureKind.notFound),
      );
      expect(
        await repository.updateLearningNotes(999, 'Notes'),
        failsWith(FailureKind.notFound),
      );
      expect(
        await repository.setLinkedSkill(999, skillId: 1),
        failsWith(FailureKind.notFound),
      );
      expect(
        await repository.setFavorite(999, isFavorite: true),
        failsWith(FailureKind.notFound),
      );
      expect(await repository.delete(999), failsWith(FailureKind.notFound));
      expect(await repository.restore(id), failsWith(FailureKind.notFound));
    });
  });

  group('failures', () {
    test('SQLITE_FULL and ENOSPC map to storageFull, other write errors to saveFailed', () async {
      final db = await store.database.open();
      final pages = (await db.rawQuery('PRAGMA page_count'))
          .single
          .values
          .single;
      await db.rawQuery('PRAGMA max_page_count = $pages');

      expect(
        await repository.create(
          LearningTopicDraft(title: 'Huge', whatToCover: 'x' * 200000),
        ),
        failsWith(FailureKind.storageFull),
      );

      await db.rawQuery('PRAGMA max_page_count = 1073741823');
      await store.failInserts('learning_topics');
      expect(
        await repository.create(const LearningTopicDraft(title: 'Fail')),
        failsWith(FailureKind.saveFailed),
      );

      final fullDisk = build(datasource: _FullDiskDatasource(store.database));
      expect(
        await fullDisk.create(const LearningTopicDraft(title: 'Disk')),
        failsWith(FailureKind.storageFull),
      );
    });

    test('a damaged database maps reads to storageUnreadable', () async {
      await repository.create(const LearningTopicDraft(title: 'Kept'));
      await store.database.close();
      store.storage.databaseFile.writeAsStringSync('garbage ' * 200);
      await store.reopen();
      skills = buildSkills();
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
    'changes fires on topic writes and skill edit, delete and restore',
    () async {
      var changes = 0;
      final subscription = repository.changes.listen((_) => changes++);
      addTearDown(subscription.cancel);
      final skillId = await createSkill('Dart');
      await pumpEventQueue();
      changes = 0;

      final id = value(
        await repository.create(const LearningTopicDraft(title: 'Dart')),
      );
      value(
        await repository.update(id, const LearningTopicDraft(title: 'Dart 2')),
      );
      value(await repository.updateStage(id, LearningStage.learned));
      value(await repository.updateLearningNotes(id, 'Done'));
      value(await repository.setLinkedSkill(id, skillId: skillId));
      value(await repository.setFavorite(id, isFavorite: true));
      value(await repository.delete(id));
      value(await repository.restore(id));
      value(
        await skills.update(
          skillId,
          const SkillDraft(name: 'Dart 3'),
          unlinked: const {},
        ),
      );
      value(await skills.delete(skillId));
      value(await skills.restore(skillId));
      await pumpEventQueue();

      expect(changes, 11);
    },
  );

  test('changes stops listening to skills when cancelled', () async {
    final lookup = FakeSkillLookup();
    repository = build(lookup: lookup);
    var changes = 0;
    final subscription = repository.changes.listen((_) => changes++);

    await subscription.cancel();
    lookup.notifyChanged();
    await pumpEventQueue();

    expect(changes, 0);
  });

  group('LearningCountImpl', () {
    test('emits the count now and after each change', () async {
      final counts = <int>[];
      final subscription = LearningCountImpl(repository)
          .watch()
          .listen((result) => counts.add(value(result)));
      addTearDown(subscription.cancel);
      Future<void> reaches(int length) async {
        while (counts.length < length) {
          await Future<void>.delayed(const Duration(milliseconds: 5));
        }
      }

      await reaches(1);
      final id = value(
        await repository.create(const LearningTopicDraft(title: 'Dart')),
      );
      await reaches(2);
      await repository.delete(id);
      await reaches(3);
      await repository.restore(id);
      await reaches(4);

      expect(counts, [0, 1, 0, 1]);
    });

    test('drops a read overtaken by a newer one', () async {
      final topics = FakeLearningTopicRepository()..holdReads = Completer();
      final counts = <int>[];
      final subscription = LearningCountImpl(topics)
          .watch()
          .listen((result) => counts.add(value(result)));
      addTearDown(subscription.cancel);
      await pumpEventQueue();

      topics.items.add(aLearningTopic());
      topics.notifyChanged();
      await pumpEventQueue();
      topics.holdReads!.complete();
      await pumpEventQueue();

      expect(counts, [1]);
    });
  });
}

final class _FullDiskDatasource extends LearningTopicLocalDatasource {
  _FullDiskDatasource(super.database);

  @override
  Future<int> insert(LearningTopicDraft draft, {required DateTime now}) =>
      throw const FileSystemException('full', 'db', OSError('No space', 28));
}
