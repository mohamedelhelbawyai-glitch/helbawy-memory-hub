import '../repositories/skill_repository.dart';

final class WatchSkills {
  const WatchSkills(this._skills);

  final SkillRepository _skills;

  Stream<void> call() => _skills.changes;
}
