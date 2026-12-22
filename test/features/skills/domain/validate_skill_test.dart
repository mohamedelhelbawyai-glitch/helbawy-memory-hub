import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/features/skills/domain/entities/skill_draft.dart';
import 'package:my_hub/features/skills/domain/usecases/validate_skill.dart';

void main() {
  const validate = ValidateSkill();

  group('ValidateSkill', () {
    test('an empty or spaces-only name is required', () {
      expect(validate(const SkillDraft()), {SkillError.nameRequired});
      expect(validate(const SkillDraft(name: '   \n\t')), {
        SkillError.nameRequired,
      });
    });

    test('any name passes', () {
      expect(validate(const SkillDraft(name: 'Dart')), isEmpty);
    });
  });
}
