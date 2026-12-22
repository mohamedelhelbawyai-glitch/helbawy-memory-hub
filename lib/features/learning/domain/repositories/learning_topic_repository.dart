import '../../../../core/result.dart';
import '../entities/learning_stage.dart';
import '../entities/learning_topic.dart';
import '../entities/learning_topic_detail.dart';
import '../entities/learning_topic_draft.dart';

abstract interface class LearningTopicRepository {
  /// Emits after every change to stored learning topics and after every change
  /// to stored skills (a linked skill may show, update, or hide).
  Stream<void> get changes;

  /// Visible topics with their resource links and tags, newest updatedAt first
  /// (then id).
  Future<Result<List<LearningTopic>>> list();

  Future<Result<int>> count();

  /// The topic with its visible linked skill (null when unlinked or
  /// soft-deleted). A deleted or absent topic fails with `notFound`.
  Future<Result<LearningTopicDetail>> find(int id);

  /// Stores a new topic under `To learn` with its links and tags; completes
  /// with its id.
  Future<Result<int>> create(LearningTopicDraft draft);

  /// Replaces a visible topic's editable form fields, links, and tags; updates
  /// `stageChangedAt` only when stage changed; preserves `learningNotes`,
  /// `linkedSkillId`, `isFavorite`, and `createdAt`; sets `updatedAt`.
  Future<Result<void>> update(int id, LearningTopicDraft draft);

  /// Changes a visible topic's stage immediately; no-op if already in [stage];
  /// otherwise sets `stageChangedAt` and `updatedAt` to now.
  Future<Result<void>> updateStage(int id, LearningStage stage);

  /// Stores trimmed [notes] (null when empty) and sets `updatedAt` to now.
  Future<Result<void>> updateLearningNotes(int id, String? notes);

  /// Links a newly created skill to a visible topic and sets `updatedAt` to
  /// now.
  Future<Result<void>> setLinkedSkill(int id, {required int skillId});

  /// Never changes `updatedAt`.
  Future<Result<void>> setFavorite(int id, {required bool isFavorite});

  /// Soft delete; links, tags, notes, and skill reference stay with the topic.
  Future<Result<void>> delete(int id);

  /// Clears the delete marker only; every other value stays intact.
  Future<Result<void>> restore(int id);
}
