import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/features/learning/domain/entities/learning_list_query.dart';
import 'package:my_hub/features/learning/domain/entities/learning_priority.dart';
import 'package:my_hub/features/learning/domain/entities/learning_stage.dart';
import 'package:my_hub/features/learning/domain/entities/learning_title_order.dart';
import 'package:my_hub/features/learning/domain/entities/learning_topic.dart';

LearningTopic _topic(
  int id, {
  String title = 'Topic',
  LearningPriority priority = LearningPriority.medium,
  DateTime? reviewOn,
  LearningStage stage = LearningStage.toLearn,
  bool isFavorite = false,
  List<String> tags = const [],
  int updated = 1,
}) => LearningTopic(
  id: id,
  title: title,
  source: null,
  whatToCover: null,
  resourceLinks: const [],
  priority: priority,
  reviewOn: reviewOn,
  stage: stage,
  stageChangedAt: null,
  learningNotes: null,
  linkedSkillId: null,
  isFavorite: isFavorite,
  tags: tags,
  createdAt: DateTime(2026, 1, 1),
  updatedAt: DateTime(2026, 2, updated),
);

List<int> _ids(List<LearningTopic> topics) =>
    topics.map((topic) => topic.id).toList();

void main() {
  group('matching', () {
    test('matchesFilters ignores stage and combines groups with AND and within groups with OR', () {
      const query = LearningListQuery(
        stage: LearningStage.toLearn,
        priorities: {LearningPriority.high, LearningPriority.low},
        favoritesOnly: true,
        tags: {'dart', 'sql'},
      );

      expect(
        query.matchesFilters(
          _topic(
            1,
            stage: LearningStage.learned,
            priority: LearningPriority.high,
            isFavorite: true,
            tags: const ['DART'],
          ),
        ),
        isTrue,
      );
      expect(
        query.matchesFilters(
          _topic(
            2,
            stage: LearningStage.toLearn,
            priority: LearningPriority.medium,
            isFavorite: true,
            tags: const ['sql'],
          ),
        ),
        isFalse,
      );
      expect(
        query.matchesFilters(
          _topic(
            3,
            stage: LearningStage.toLearn,
            priority: LearningPriority.low,
            isFavorite: false,
            tags: const ['sql'],
          ),
        ),
        isFalse,
      );
      expect(
        query.matchesFilters(
          _topic(
            4,
            stage: LearningStage.toLearn,
            priority: LearningPriority.high,
            isFavorite: true,
            tags: const ['flutter'],
          ),
        ),
        isFalse,
      );
    });

    test('matches requires the selected stage in addition to filters', () {
      const query = LearningListQuery(
        stage: LearningStage.learning,
        priorities: {LearningPriority.high},
      );
      expect(
        query.matches(
          _topic(
            1,
            stage: LearningStage.learning,
            priority: LearningPriority.high,
          ),
        ),
        isTrue,
      );
      expect(
        query.matches(
          _topic(
            2,
            stage: LearningStage.toLearn,
            priority: LearningPriority.high,
          ),
        ),
        isFalse,
      );
    });

    test('tags match ignoring case and outer spaces via keyOf', () {
      final topics = [
        _topic(1, tags: const ['Dart']),
        _topic(2, tags: const [' SQL ']),
        _topic(3, tags: const ['Flutter']),
      ];
      expect(
        _ids(
          const LearningListQuery(tags: {'dart', 'sql'})
              .select(topics, LearningTitleOrder.latinFirst),
        ),
        [2, 1],
      );
    });
  });

  group('sorts', () {
    test('priorityThenReviewDate sorts High→Medium→Low, earliest reviewOn first, undated last, then updatedAt DESC, id DESC', () {
      final topics = [
        _topic(
          1,
          priority: LearningPriority.low,
          reviewOn: DateTime(2026, 3, 1),
        ),
        _topic(2, priority: LearningPriority.high),
        _topic(
          3,
          priority: LearningPriority.high,
          reviewOn: DateTime(2026, 4, 1),
          updated: 1,
        ),
        _topic(
          4,
          priority: LearningPriority.high,
          reviewOn: DateTime(2026, 4, 1),
          updated: 2,
        ),
        _topic(
          5,
          priority: LearningPriority.high,
          reviewOn: DateTime(2026, 4, 1),
          updated: 2,
        ),
        _topic(
          6,
          priority: LearningPriority.high,
          reviewOn: DateTime(2026, 3, 15),
        ),
        _topic(
          7,
          priority: LearningPriority.medium,
          reviewOn: DateTime(2026, 3, 10),
        ),
        _topic(8, priority: LearningPriority.medium, updated: 5),
      ];

      expect(
        _ids(
          const LearningListQuery().select(
            topics,
            LearningTitleOrder.latinFirst,
          ),
        ),
        [6, 5, 4, 3, 2, 7, 8, 1],
      );
    });

    test('reviewDate sorts earliest first, undated last, then priority High→Low, updatedAt DESC, id DESC', () {
      final topics = [
        _topic(1, priority: LearningPriority.high),
        _topic(2, priority: LearningPriority.low, updated: 3),
        _topic(
          3,
          priority: LearningPriority.low,
          reviewOn: DateTime(2026, 3, 1),
        ),
        _topic(
          4,
          priority: LearningPriority.high,
          reviewOn: DateTime(2026, 3, 1),
          updated: 1,
        ),
        _topic(
          5,
          priority: LearningPriority.high,
          reviewOn: DateTime(2026, 3, 1),
          updated: 2,
        ),
        _topic(
          6,
          priority: LearningPriority.high,
          reviewOn: DateTime(2026, 3, 1),
          updated: 2,
        ),
        _topic(
          7,
          priority: LearningPriority.medium,
          reviewOn: DateTime(2026, 4, 1),
        ),
      ];

      expect(
        _ids(
          const LearningListQuery(sort: LearningSort.reviewDate)
              .select(topics, LearningTitleOrder.latinFirst),
        ),
        [6, 5, 4, 3, 7, 1, 2],
      );
    });

    test('titleAToZ uses LearningTitleOrder, breaking ties by updatedAt DESC then id DESC', () {
      final topics = [
        _topic(1, title: 'تعلم'),
        _topic(2, title: 'beta'),
        _topic(3, title: 'Alpha', updated: 1),
        _topic(4, title: 'alpha', updated: 2),
        _topic(5, title: 'ALPHA', updated: 2),
      ];

      expect(
        _ids(
          const LearningListQuery(sort: LearningSort.titleAToZ)
              .select(topics, LearningTitleOrder.latinFirst),
        ),
        [5, 4, 3, 2, 1],
      );
      expect(
        _ids(
          const LearningListQuery(sort: LearningSort.titleAToZ)
              .select(topics, LearningTitleOrder.arabicFirst),
        ),
        [1, 5, 4, 3, 2],
      );
    });

    test('recentlyUpdated sorts by updatedAt DESC then id DESC', () {
      final topics = [
        _topic(1, updated: 2),
        _topic(2, updated: 5),
        _topic(3, updated: 2),
      ];

      expect(
        _ids(
          const LearningListQuery(sort: LearningSort.recentlyUpdated)
              .select(topics, LearningTitleOrder.latinFirst),
        ),
        [2, 3, 1],
      );
    });
  });

  group('counts and tag options', () {
    test('matchCount counts only topics matching in the selected tab', () {
      final topics = [
        _topic(1, stage: LearningStage.toLearn, isFavorite: true),
        _topic(2, stage: LearningStage.toLearn, isFavorite: false),
        _topic(3, stage: LearningStage.learned, isFavorite: true),
      ];
      expect(
        const LearningListQuery(
          stage: LearningStage.toLearn,
          favoritesOnly: true,
        ).matchCount(topics),
        1,
      );
      expect(
        const LearningListQuery(
          stage: LearningStage.learned,
          favoritesOnly: true,
        ).matchCount(topics),
        1,
      );
    });

    test(
      'countByStage includes every stage with 0 when empty, ignoring filters',
      () {
        final topics = [
          _topic(1, stage: LearningStage.toLearn),
          _topic(2, stage: LearningStage.toLearn),
          _topic(3, stage: LearningStage.learned),
        ];
        expect(LearningListQuery.countByStage(topics), {
          LearningStage.toLearn: 2,
          LearningStage.learning: 0,
          LearningStage.learned: 1,
        });
      },
    );

    test('tagOptionsOf merges case variants using newest topic spelling (tie: higher id) and sorts by LearningTitleOrder', () {
      final topics = [
        _topic(1, tags: const ['dart', 'برمجة'], updated: 1),
        _topic(2, tags: const ['Dart'], updated: 3),
        _topic(3, tags: const ['DART'], updated: 3),
        _topic(4, tags: const ['sql'], updated: 2),
      ];

      expect(
        LearningListQuery.tagOptionsOf(topics, LearningTitleOrder.latinFirst),
        const [
          LearningTagOption(key: 'dart', label: 'DART'),
          LearningTagOption(key: 'sql', label: 'sql'),
          LearningTagOption(key: 'برمجة', label: 'برمجة'),
        ],
      );
      expect(
        LearningListQuery.tagOptionsOf(topics, LearningTitleOrder.arabicFirst),
        const [
          LearningTagOption(key: 'برمجة', label: 'برمجة'),
          LearningTagOption(key: 'dart', label: 'DART'),
          LearningTagOption(key: 'sql', label: 'sql'),
        ],
      );
    });
  });

  group('query state helpers', () {
    test(
      'activeCount sums priorities, tags, favoritesOnly and non-default sort',
      () {
        expect(const LearningListQuery().activeCount, 0);
        expect(
          const LearningListQuery(stage: LearningStage.learned).activeCount,
          0,
        );
        expect(
          const LearningListQuery(
            priorities: {LearningPriority.high, LearningPriority.low},
            favoritesOnly: true,
            tags: {'dart'},
            sort: LearningSort.titleAToZ,
          ).activeCount,
          5,
        );
      },
    );

    test('cleared keeps stage and resets filters and sort', () {
      const query = LearningListQuery(
        stage: LearningStage.learning,
        priorities: {LearningPriority.high},
        favoritesOnly: true,
        tags: {'dart'},
        sort: LearningSort.reviewDate,
      );
      expect(
        query.cleared(),
        const LearningListQuery(stage: LearningStage.learning),
      );
    });

    test('copyWith and removal helpers update single facets and support value equality', () {
      const base = LearningListQuery(
        stage: LearningStage.learning,
        priorities: {LearningPriority.high, LearningPriority.medium},
        favoritesOnly: true,
        tags: {'dart', 'sql'},
        sort: LearningSort.reviewDate,
      );

      expect(base.withoutPriority(LearningPriority.high).priorities, {
        LearningPriority.medium,
      });
      expect(base.withoutTag('dart').tags, {'sql'});
      expect(base.withoutFavoritesOnly().favoritesOnly, isFalse);
      expect(base.withDefaultSort().sort, LearningSort.priorityThenReviewDate);
      expect(
        base.copyWith(stage: LearningStage.learned).stage,
        LearningStage.learned,
      );

      const same = LearningListQuery(
        stage: LearningStage.learning,
        priorities: {LearningPriority.medium, LearningPriority.high},
        favoritesOnly: true,
        tags: {'sql', 'dart'},
        sort: LearningSort.reviewDate,
      );
      expect(base, same);
      expect(base.hashCode, same.hashCode);
    });
  });
}
