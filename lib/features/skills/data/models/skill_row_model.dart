import '../../domain/entities/skill.dart';
import '../../domain/entities/skill_draft.dart';
import '../../domain/entities/skill_level.dart';

/// Translates between `skills` rows and skills.
abstract final class SkillRowModel {
  static const levelNames = {
    SkillLevel.beginner: 'beginner',
    SkillLevel.intermediate: 'intermediate',
    SkillLevel.advanced: 'advanced',
  };

  /// A new skill: not a favorite, created now.
  static Map<String, Object?> newRowOf(SkillDraft draft, int now) => {
    ...rowOf(draft, now),
    'is_favorite': 0,
    'created_at': now,
  };

  /// The values of a save, keeping `created_at` and `is_favorite`.
  static Map<String, Object?> rowOf(SkillDraft draft, int now) => {
    'name': draft.name,
    'category': _optional(draft.category),
    'level': levelNames[draft.level],
    'years_of_experience': draft.yearsOfExperience,
    'last_used': switch (draft.lastUsed) {
      final date? => _encodeDate(date),
      null => null,
    },
    'notes': _optional(draft.notes),
    'updated_at': now,
  };

  static Skill skillOf(
    Map<String, Object?> row, {
    required List<String> tags,
  }) => Skill(
    id: row['id']! as int,
    name: row['name']! as String,
    category: row['category'] as String?,
    level: levelOf(row['level']! as String),
    yearsOfExperience: row['years_of_experience']! as int,
    lastUsed: switch (row['last_used']) {
      final String date => _decodeDate(date),
      _ => null,
    },
    notes: row['notes'] as String?,
    isFavorite: (row['is_favorite']! as int) == 1,
    tags: tags,
    createdAt: _decodeTime(row['created_at']! as int),
    updatedAt: _decodeTime(row['updated_at']! as int),
  );

  static SkillLevel levelOf(String name) =>
      levelNames.entries.firstWhere((entry) => entry.value == name).key;

  static String? _optional(String value) => value.trim().isEmpty ? null : value;

  /// `YYYY-MM-DD`, which also sorts by date.
  static String _encodeDate(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  static DateTime _decodeDate(String date) => DateTime.parse(date);

  static DateTime _decodeTime(int epochMilliseconds) =>
      DateTime.fromMillisecondsSinceEpoch(epochMilliseconds);
}
