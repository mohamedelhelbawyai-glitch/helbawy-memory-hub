import '../../../../core/result.dart';
import '../entities/skill.dart';
import '../entities/skill_detail.dart';
import '../entities/skill_draft.dart';

abstract interface class SkillRepository {
  /// Emits after every change to stored skills and after every change to
  /// stored certificates, since links may show or hide.
  Stream<void> get changes;

  /// Visible skills with their tags, newest updatedAt first (then id).
  Future<Result<List<Skill>>> list();

  Future<Result<int>> count();

  /// The skill with its visible linked certificates, in no promised order.
  /// A deleted or absent skill fails with `notFound`.
  Future<Result<SkillDetail>> find(int id);

  /// Stores a new skill with its tags and links; completes with its id.
  Future<Result<int>> create(SkillDraft draft);

  /// Replaces a visible skill's fields and tags, removes the [unlinked]
  /// certificate links, adds the draft's links, and sets updatedAt.
  /// A deleted or absent skill fails with `notFound`.
  Future<Result<void>> update(
    int id,
    SkillDraft draft, {
    required Set<int> unlinked,
  });

  /// Never changes updatedAt.
  Future<Result<void>> setFavorite(int id, {required bool isFavorite});

  /// Soft delete; tags and links stay with the skill.
  Future<Result<void>> delete(int id);

  /// Clears the delete marker only; every other value and link stays.
  Future<Result<void>> restore(int id);
}
