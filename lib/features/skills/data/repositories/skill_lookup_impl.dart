import '../../../../core/result.dart';
import '../../../../shared/skill_lookup/domain/entities/skill_reference.dart';
import '../../../../shared/skill_lookup/domain/repositories/skill_lookup.dart';
import '../../domain/entities/skill.dart';
import '../../domain/entities/skill_level.dart';
import '../../domain/repositories/skill_repository.dart';

final class SkillLookupImpl implements SkillLookup {
  const SkillLookupImpl(this._skills);

  final SkillRepository _skills;

  @override
  Stream<void> get changes => _skills.changes;

  @override
  Future<Result<SkillReference?>> findVisible(int id) async =>
      switch (await _skills.list()) {
        Success(:final value) => Success(_referenceOf(value, id)),
        Failed(:final failure) => Failed(failure),
      };

  static SkillReference? _referenceOf(List<Skill> skills, int id) {
    for (final skill in skills) {
      if (skill.id == id) {
        return SkillReference(
          id: skill.id,
          name: skill.name,
          level: _levelOf(skill.level),
        );
      }
    }
    return null;
  }

  static SkillReferenceLevel _levelOf(SkillLevel level) => switch (level) {
    SkillLevel.beginner => SkillReferenceLevel.beginner,
    SkillLevel.intermediate => SkillReferenceLevel.intermediate,
    SkillLevel.advanced => SkillReferenceLevel.advanced,
  };
}
