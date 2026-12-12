import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/features/learning/domain/entities/learning_link_draft.dart';
import 'package:my_hub/features/learning/domain/entities/learning_priority.dart';
import 'package:my_hub/features/learning/domain/entities/learning_stage.dart';
import 'package:my_hub/features/learning/domain/entities/learning_topic.dart';
import 'package:my_hub/features/learning/domain/entities/learning_topic_detail.dart';
import 'package:my_hub/features/learning/domain/entities/learning_topic_draft.dart';
import 'package:my_hub/shared/skill_lookup/domain/entities/skill_reference.dart';

LearningTopic _topic({
  String? source = 'Official docs',
  String? whatToCover = 'Isolates and ports',
  List<String> resourceLinks = const ['https://dart.dev'],
  LearningPriority priority = LearningPriority.high,
  DateTime? reviewOn,
  LearningStage stage = LearningStage.learning,
  DateTime? stageChangedAt,
  String? learningNotes = 'Learned spawn and SendPort',
  int? linkedSkillId,
  bool isFavorite = false,
  List<String> tags = const ['dart'],
}) => LearningTopic(
  id: 7,
  title: 'Dart isolates',
  source: source,
  whatToCover: whatToCover,
  resourceLinks: resourceLinks,
  priority: priority,
  reviewOn: reviewOn,
  stage: stage,
  stageChangedAt: stageChangedAt,
  learningNotes: learningNotes,
  linkedSkillId: linkedSkillId,
  isFavorite: isFavorite,
  tags: tags,
  createdAt: DateTime(2026, 1, 1),
  updatedAt: DateTime(2026, 1, 2),
);

void main() {
  group('LearningPriority.sortRank', () {
    test('ranks High before Medium before Low', () {
      expect(LearningPriority.high.sortRank, 0);
      expect(LearningPriority.medium.sortRank, 1);
      expect(LearningPriority.low.sortRank, 2);
    });
  });

  group('LearningTopic.savedNotesForSkill', () {
    test('returns learningNotes when non-empty', () {
      final topic = _topic(
        learningNotes: 'My notes',
        whatToCover: 'Plan to cover',
      );
      expect(topic.savedNotesForSkill, 'My notes');
    });

    test('falls back to whatToCover when learningNotes is null or empty', () {
      expect(
        _topic(
          learningNotes: null,
          whatToCover: 'Plan to cover',
        ).savedNotesForSkill,
        'Plan to cover',
      );
      expect(
        _topic(
          learningNotes: '',
          whatToCover: 'Plan to cover',
        ).savedNotesForSkill,
        'Plan to cover',
      );
    });

    test(
      'returns empty string when both learningNotes and whatToCover are empty',
      () {
        expect(
          _topic(learningNotes: null, whatToCover: null).savedNotesForSkill,
          '',
        );
        expect(
          _topic(learningNotes: '', whatToCover: '').savedNotesForSkill,
          '',
        );
      },
    );
  });

  group('LearningTopicDetail', () {
    const linked = SkillReference(
      id: 42,
      name: 'Dart',
      level: SkillReferenceLevel.beginner,
    );

    test('hasVisibleLinkedSkill reflects whether linkedSkill is non-null', () {
      expect(
        LearningTopicDetail(
          _topic(linkedSkillId: 42),
          linked,
        ).hasVisibleLinkedSkill,
        isTrue,
      );
      expect(
        LearningTopicDetail(
          _topic(linkedSkillId: 42),
          null,
        ).hasVisibleLinkedSkill,
        isFalse,
      );
    });

    test(
      'canAddAsSkill is true only when Learned and no visible linked skill',
      () {
        expect(
          LearningTopicDetail(
            _topic(stage: LearningStage.learned),
            null,
          ).canAddAsSkill,
          isTrue,
        );
        expect(
          LearningTopicDetail(
            _topic(stage: LearningStage.learned, linkedSkillId: 42),
            linked,
          ).canAddAsSkill,
          isFalse,
        );
        expect(
          LearningTopicDetail(
            _topic(stage: LearningStage.toLearn),
            null,
          ).canAddAsSkill,
          isFalse,
        );
        expect(
          LearningTopicDetail(
            _topic(stage: LearningStage.learning),
            null,
          ).canAddAsSkill,
          isFalse,
        );
        expect(
          LearningTopicDetail(
            _topic(stage: LearningStage.learning, linkedSkillId: 42),
            linked,
          ).canAddAsSkill,
          isFalse,
        );
      },
    );

    test('value equality compares topic and linkedSkill', () {
      final first = LearningTopicDetail(_topic(), linked);
      final second = LearningTopicDetail(_topic(), linked);
      final third = LearningTopicDetail(_topic(), null);
      expect(first, second);
      expect(first.hashCode, second.hashCode);
      expect(first == third, isFalse);
    });
  });

  group('LearningTopicDraft', () {
    test(
      'defaults to Medium priority, 1 empty link row key 0, and To learn stage',
      () {
        const draft = LearningTopicDraft();
        expect(draft.title, '');
        expect(draft.source, '');
        expect(draft.whatToCover, '');
        expect(draft.priority, LearningPriority.medium);
        expect(draft.reviewOn, isNull);
        expect(draft.stage, LearningStage.toLearn);
        expect(draft.links, const [LearningLinkDraft(key: 0)]);
        expect(draft.tags, isEmpty);
      },
    );

    test('limitTitle keeps 80 runes in English, Arabic and emoji', () {
      expect(LearningTopicDraft.limitTitle('a' * 81), 'a' * 80);
      expect(LearningTopicDraft.limitTitle('ب' * 81).runes.length, 80);
      expect(LearningTopicDraft.limitTitle('${'a' * 79}😀!'), '${'a' * 79}😀');
    });

    test(
      'tags trim, drop one leading #, ignore empty, case-duplicate and 9th',
      () {
        var draft = const LearningTopicDraft()
            .withTag('  #Dart ')
            .withTag(' ')
            .withTag('#')
            .withTag('dart')
            .withTag('#DART');
        expect(draft.tags, ['Dart']);
        for (var i = 0; i < 10; i++) {
          draft = draft.withTag('t$i');
        }
        expect(draft.tags.length, LearningTopicDraft.maxTags);
        expect(draft.withoutTag('Dart').tags.contains('Dart'), isFalse);
      },
    );

    test('withLinkAdded, withLinkChanged and withLinkRemoved manage rows', () {
      var draft = const LearningTopicDraft()
          .withLinkChanged(0, 'https://dart.dev')
          .withLinkAdded(1)
          .withLinkChanged(1, 'https://flutter.dev');
      expect(draft.links, const [
        LearningLinkDraft(key: 0, url: 'https://dart.dev'),
        LearningLinkDraft(key: 1, url: 'https://flutter.dev'),
      ]);

      // Removing a row when >1 exists deletes that row.
      draft = draft.withLinkRemoved(0, replacementKey: 2);
      expect(draft.links, const [
        LearningLinkDraft(key: 1, url: 'https://flutter.dev'),
      ]);

      // Removing the sole row clears it to empty using replacementKey.
      draft = draft.withLinkRemoved(1, replacementKey: 3);
      expect(draft.links, const [LearningLinkDraft(key: 3)]);
    });

    test(
      'withReviewOn sets past, today or future calendar dates and clears',
      () {
        final past = const LearningTopicDraft().withReviewOn(
          DateTime(2020, 1, 1),
        );
        expect(past.reviewOn, DateTime(2020, 1, 1));

        final future = past.withReviewOn(DateTime(2030, 6, 15));
        expect(future.reviewOn, DateTime(2030, 6, 15));

        expect(future.withReviewOn(null).reviewOn, isNull);
      },
    );

    test(
      'resolvedLinks drops blank rows and trims remaining URLs in order',
      () {
        const draft = LearningTopicDraft(
          links: [
            LearningLinkDraft(key: 0, url: '  '),
            LearningLinkDraft(key: 1, url: '  https://dart.dev/guides  '),
            LearningLinkDraft(key: 2, url: ''),
            LearningLinkDraft(key: 3, url: ' http://example.com '),
          ],
        );
        expect(draft.resolvedLinks, [
          'https://dart.dev/guides',
          'http://example.com',
        ]);
      },
    );

    test('resolvedForSave trims text, limits title and drops blank links', () {
      final draft = LearningTopicDraft(
        title: '  ${'a' * 85}  ',
        source: '  Official docs  ',
        whatToCover: '  Isolates  ',
        links: const [
          LearningLinkDraft(key: 0, url: '   '),
          LearningLinkDraft(key: 1, url: ' https://dart.dev '),
          LearningLinkDraft(key: 2, url: ' http://example.com '),
        ],
      ).resolvedForSave();

      expect(draft.title, 'a' * 80);
      expect(draft.source, 'Official docs');
      expect(draft.whatToCover, 'Isolates');
      expect(draft.links, const [
        LearningLinkDraft(key: 1, url: 'https://dart.dev'),
        LearningLinkDraft(key: 2, url: 'http://example.com'),
      ]);
    });

    test('of copies editable fields, excludes learningNotes, and seeds 1 empty row if no links', () {
      final topicWithLinks = _topic(
        reviewOn: DateTime(2027, 2, 10),
        resourceLinks: const ['https://dart.dev', 'https://flutter.dev'],
        learningNotes: 'Kept on detail only',
      );
      final draftWithLinks = LearningTopicDraft.of(topicWithLinks);
      expect(draftWithLinks.title, 'Dart isolates');
      expect(draftWithLinks.source, 'Official docs');
      expect(draftWithLinks.whatToCover, 'Isolates and ports');
      expect(draftWithLinks.priority, LearningPriority.high);
      expect(draftWithLinks.reviewOn, DateTime(2027, 2, 10));
      expect(draftWithLinks.stage, LearningStage.learning);
      expect(draftWithLinks.tags, ['dart']);
      expect(draftWithLinks.links, const [
        LearningLinkDraft(key: 0, url: 'https://dart.dev'),
        LearningLinkDraft(key: 1, url: 'https://flutter.dev'),
      ]);

      final topicWithoutLinks = _topic(
        source: null,
        whatToCover: null,
        resourceLinks: const [],
      );
      final draftWithoutLinks = LearningTopicDraft.of(topicWithoutLinks);
      expect(draftWithoutLinks.source, '');
      expect(draftWithoutLinks.whatToCover, '');
      expect(draftWithoutLinks.links, const [LearningLinkDraft(key: 0)]);
    });

    test('equality compares link URLs in order ignoring local keys', () {
      const a = LearningTopicDraft(
        title: 'Dart',
        links: [
          LearningLinkDraft(key: 0, url: 'https://dart.dev'),
          LearningLinkDraft(key: 1, url: 'https://flutter.dev'),
        ],
      );
      const sameDifferentKeys = LearningTopicDraft(
        title: 'Dart',
        links: [
          LearningLinkDraft(key: 10, url: 'https://dart.dev'),
          LearningLinkDraft(key: 20, url: 'https://flutter.dev'),
        ],
      );
      const swappedOrder = LearningTopicDraft(
        title: 'Dart',
        links: [
          LearningLinkDraft(key: 0, url: 'https://flutter.dev'),
          LearningLinkDraft(key: 1, url: 'https://dart.dev'),
        ],
      );

      expect(a, sameDifferentKeys);
      expect(a.hashCode, sameDifferentKeys.hashCode);
      expect(a == swappedOrder, isFalse);
    });
  });
}
