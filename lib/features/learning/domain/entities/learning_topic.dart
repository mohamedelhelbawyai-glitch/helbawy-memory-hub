import 'learning_priority.dart';
import 'learning_stage.dart';

/// A learning topic stored on this device.
final class LearningTopic {
  const LearningTopic({
    required this.id,
    required this.title,
    required this.source,
    required this.whatToCover,
    required this.resourceLinks,
    required this.priority,
    required this.reviewOn,
    required this.stage,
    required this.stageChangedAt,
    required this.learningNotes,
    required this.linkedSkillId,
    required this.isFavorite,
    required this.tags,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final String title;

  /// Trimmed; null when not filled.
  final String? source;

  /// Trimmed; null when not filled.
  final String? whatToCover;

  /// Trimmed valid URLs in the order the owner added them.
  final List<String> resourceLinks;
  final LearningPriority priority;

  /// A calendar date; null when not set.
  final DateTime? reviewOn;
  final LearningStage stage;

  /// Null until the topic's stage first changes.
  final DateTime? stageChangedAt;

  /// Trimmed; null when not filled.
  final String? learningNotes;

  /// At most one linked skill id; null when unlinked.
  final int? linkedSkillId;
  final bool isFavorite;

  /// In the order the owner added them.
  final List<String> tags;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Notes pre-filled when turning this topic into a skill: saved learning
  /// notes first, falling back to what to cover, else empty.
  String get savedNotesForSkill {
    final notes = learningNotes;
    if (notes != null && notes.isNotEmpty) return notes;
    final cover = whatToCover;
    if (cover != null && cover.isNotEmpty) return cover;
    return '';
  }

  LearningTopic copyWith({
    bool? isFavorite,
    LearningStage? stage,
    DateTime? stageChangedAt,
  }) => LearningTopic(
    id: id,
    title: title,
    source: source,
    whatToCover: whatToCover,
    resourceLinks: resourceLinks,
    priority: priority,
    reviewOn: reviewOn,
    stage: stage ?? this.stage,
    stageChangedAt: stageChangedAt ?? this.stageChangedAt,
    learningNotes: learningNotes,
    linkedSkillId: linkedSkillId,
    isFavorite: isFavorite ?? this.isFavorite,
    tags: tags,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );

  @override
  bool operator ==(Object other) =>
      other is LearningTopic &&
      other.id == id &&
      other.title == title &&
      other.source == source &&
      other.whatToCover == whatToCover &&
      other.resourceLinks.length == resourceLinks.length &&
      other.resourceLinks.indexed.every(
        (entry) => resourceLinks[entry.$1] == entry.$2,
      ) &&
      other.priority == priority &&
      other.reviewOn == reviewOn &&
      other.stage == stage &&
      other.stageChangedAt == stageChangedAt &&
      other.learningNotes == learningNotes &&
      other.linkedSkillId == linkedSkillId &&
      other.isFavorite == isFavorite &&
      other.tags.length == tags.length &&
      other.tags.indexed.every((entry) => tags[entry.$1] == entry.$2) &&
      other.createdAt == createdAt &&
      other.updatedAt == updatedAt;

  @override
  int get hashCode => Object.hash(
    id,
    title,
    source,
    whatToCover,
    Object.hashAll(resourceLinks),
    priority,
    reviewOn,
    stage,
    stageChangedAt,
    learningNotes,
    linkedSkillId,
    isFavorite,
    Object.hashAll(tags),
    createdAt,
    updatedAt,
  );
}
