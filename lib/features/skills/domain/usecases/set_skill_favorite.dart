import '../../../../core/result.dart';
import '../repositories/skill_repository.dart';

final class SetSkillFavorite {
  const SetSkillFavorite(this._skills);

  final SkillRepository _skills;

  Future<Result<void>> call(int id, {required bool isFavorite}) =>
      _skills.setFavorite(id, isFavorite: isFavorite);
}
