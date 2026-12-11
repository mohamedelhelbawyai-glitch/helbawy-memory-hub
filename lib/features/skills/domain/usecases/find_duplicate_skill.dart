import '../../../../core/result.dart';
import '../entities/skill_duplicate.dart';
import '../repositories/skill_repository.dart';

/// Whether another visible skill already has [name], ignoring case and outer
/// spaces. A failed read stays a failure.
final class FindDuplicateSkill {
  const FindDuplicateSkill(this._skills);

  final SkillRepository _skills;

  Future<Result<DuplicateCheck>> call(String name, {int? excludingId}) async =>
      switch (await _skills.list()) {
        Success(:final value) => Success(
          SkillDuplicates.find(name, value, excludingId: excludingId),
        ),
        Failed(:final failure) => Failed(failure),
      };
}
