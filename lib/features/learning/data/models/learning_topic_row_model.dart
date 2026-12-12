import '../../domain/entities/learning_priority.dart';
import '../../domain/entities/learning_stage.dart';
import '../../domain/entities/learning_topic.dart';
import '../../domain/entities/learning_topic_draft.dart';

/// Translates between `learning_topics` rows and [LearningTopic] entities.
abstract final class LearningTopicRowModel {
  static const priorityNames = {
    LearningPriority.low: 'low',
    LearningPriority.medium: 'medium',
    LearningPriority.high: 'high',
  };

  static const stageNames = {
    LearningStage.toLearn: 'to_learn',
    LearningStage.learning: 'learning',
    LearningStage.learned: 'learned',
  };

  /// A new learning topic: always starts in `To learn`, not a favorite,
  /// without stage-change date, learning notes, or linked skill.
  static Map<String, Object?> newRowOf(LearningTopicDraft draft, int now) => {
    'title': draft.title,
    'source': optionalText(draft.source),
    'what_to_cover': optionalText(draft.whatToCover),
    'priority': priorityNames[draft.priority],
    'review_on': _encodeOptionalDate(draft.reviewOn),
    'stage': stageNames[LearningStage.toLearn],
    'stage_changed_at': null,
    'learning_notes': null,
    'linked_skill_id': null,
    'is_favorite': 0,
    'created_at': now,
    'updated_at': now,
  };

  /// Editable form values for an update; keeps `learning_notes`,
  /// `linked_skill_id`, `is_favorite`, and `created_at` untouched.
  static Map<String, Object?> updateRowOf(
    LearningTopicDraft draft, {
    required int? stageChangedAt,
    required int now,
  }) => {
    'title': draft.title,
    'source': optionalText(draft.source),
    'what_to_cover': optionalText(draft.whatToCover),
    'priority': priorityNames[draft.priority],
    'review_on': _encodeOptionalDate(draft.reviewOn),
    'stage': stageNames[draft.stage],
    'stage_changed_at': stageChangedAt,
    'updated_at': now,
  };

  static LearningTopic topicOf(
    Map<String, Object?> row, {
    required List<String> links,
    required List<String> tags,
  }) => LearningTopic(
    id: row['id']! as int,
    title: row['title']! as String,
    source: row['source'] as String?,
    whatToCover: row['what_to_cover'] as String?,
    resourceLinks: links,
    priority: priorityOf(row['priority']! as String),
    reviewOn: switch (row['review_on']) {
      final String date => _decodeDate(date),
      _ => null,
    },
    stage: stageOf(row['stage']! as String),
    stageChangedAt: switch (row['stage_changed_at']) {
      final int epochMs => _decodeTime(epochMs),
      _ => null,
    },
    learningNotes: row['learning_notes'] as String?,
    linkedSkillId: row['linked_skill_id'] as int?,
    isFavorite: (row['is_favorite']! as int) == 1,
    tags: tags,
    createdAt: _decodeTime(row['created_at']! as int),
    updatedAt: _decodeTime(row['updated_at']! as int),
  );

  static LearningPriority priorityOf(String name) =>
      priorityNames.entries.firstWhere((entry) => entry.value == name).key;

  static LearningStage stageOf(String name) =>
      stageNames.entries.firstWhere((entry) => entry.value == name).key;

  static String? optionalText(String? value) {
    if (value == null) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  static String? _encodeOptionalDate(DateTime? date) =>
      date == null ? null : _encodeDate(date);

  /// `YYYY-MM-DD`, which also sorts by calendar date.
  static String _encodeDate(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  static DateTime _decodeDate(String date) => DateTime.parse(date);

  static DateTime _decodeTime(int epochMilliseconds) =>
      DateTime.fromMillisecondsSinceEpoch(epochMilliseconds);
}
