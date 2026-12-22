import 'skill_level.dart';

/// A skill stored on this device.
final class Skill {
  const Skill({
    required this.id,
    required this.name,
    required this.category,
    required this.level,
    required this.yearsOfExperience,
    required this.lastUsed,
    required this.notes,
    required this.isFavorite,
    required this.tags,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final String name;

  /// Trimmed; null when there is none.
  final String? category;
  final SkillLevel level;

  /// Whole years, 0 to 60.
  final int yearsOfExperience;

  /// A calendar date; null when not set.
  final DateTime? lastUsed;

  /// Null when not filled.
  final String? notes;
  final bool isFavorite;

  /// In the order the owner added them.
  final List<String> tags;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Orders the most recently updated skill first; on a tie, the higher id.
  static int newestFirst(Skill a, Skill b) {
    final byUpdate = b.updatedAt.compareTo(a.updatedAt);
    return byUpdate != 0 ? byUpdate : b.id.compareTo(a.id);
  }

  /// The most recently updated of [skills]; on a tie, the higher id.
  static Skill newestOf(Iterable<Skill> skills) =>
      skills.reduce((a, b) => newestFirst(a, b) <= 0 ? a : b);

  Skill copyWith({bool? isFavorite}) => Skill(
    id: id,
    name: name,
    category: category,
    level: level,
    yearsOfExperience: yearsOfExperience,
    lastUsed: lastUsed,
    notes: notes,
    isFavorite: isFavorite ?? this.isFavorite,
    tags: tags,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );

  @override
  bool operator ==(Object other) =>
      other is Skill &&
      other.id == id &&
      other.name == name &&
      other.category == category &&
      other.level == level &&
      other.yearsOfExperience == yearsOfExperience &&
      other.lastUsed == lastUsed &&
      other.notes == notes &&
      other.isFavorite == isFavorite &&
      other.createdAt == createdAt &&
      other.updatedAt == updatedAt &&
      other.tags.length == tags.length &&
      other.tags.indexed.every((entry) => tags[entry.$1] == entry.$2);

  @override
  int get hashCode => Object.hash(
    id,
    name,
    category,
    level,
    yearsOfExperience,
    lastUsed,
    notes,
    isFavorite,
    createdAt,
    updatedAt,
    Object.hashAll(tags),
  );
}
