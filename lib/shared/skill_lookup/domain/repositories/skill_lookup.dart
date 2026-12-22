import '../../../../core/result.dart';
import '../entities/skill_reference.dart';

/// Read-only access to the owner's skills, for areas outside that feature.
abstract interface class SkillLookup {
  /// Emits after every change to stored skills, including delete and Undo.
  Stream<void> get changes;

  /// The non-deleted skill with [id], or null if deleted or absent.
  /// A failure means skills cannot be read.
  Future<Result<SkillReference?>> findVisible(int id);
}
