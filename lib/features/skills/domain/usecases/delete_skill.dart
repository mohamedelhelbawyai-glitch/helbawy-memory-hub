import '../../../../core/result.dart';
import '../repositories/skill_repository.dart';

final class DeleteSkill {
  const DeleteSkill(this._skills);

  /// How long a delete can be undone.
  static const undoWindow = Duration(seconds: 5);

  final SkillRepository _skills;

  Future<Result<void>> call(int id) => _skills.delete(id);
}
