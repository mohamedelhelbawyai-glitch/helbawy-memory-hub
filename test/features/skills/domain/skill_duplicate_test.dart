import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/skills/domain/entities/skill_duplicate.dart';
import 'package:my_hub/features/skills/domain/entities/skill.dart';
import 'package:my_hub/features/skills/domain/entities/skill_level.dart';
import 'package:my_hub/features/skills/domain/usecases/find_duplicate_skill.dart';

import '../../../support/certificate_store.dart' show failsWith, value;
import '../../../support/skill_fakes.dart';

Skill skill(int id, String name, {DateTime? updatedAt}) => Skill(
  id: id,
  name: name,
  category: null,
  level: SkillLevel.beginner,
  yearsOfExperience: 0,
  lastUsed: null,
  notes: null,
  isFavorite: false,
  tags: const [],
  createdAt: DateTime(2026),
  updatedAt: updatedAt ?? DateTime(2026),
);

void main() {
  group('SkillDuplicates.find', () {
    test('matches after trimming and ignoring case', () {
      expect(
        SkillDuplicates.find('  dart and FLUTTER ', [
          skill(1, 'Dart and Flutter'),
        ]),
        const DuplicateOf(1),
      );
    });

    test('never matches the skill being edited', () {
      expect(
        SkillDuplicates.find('Dart', [skill(1, 'Dart')], excludingId: 1),
        const NoDuplicate(),
      );
    });

    test('still matches another skill when one is excluded', () {
      expect(
        SkillDuplicates.find('Dart', [
          skill(1, 'Dart'),
          skill(2, 'dart'),
        ], excludingId: 1),
        const DuplicateOf(2),
      );
    });

    test(
      'only looks at the skills it is given, so deleted ones never match',
      () {
        expect(
          SkillDuplicates.find('Dart', [skill(2, 'Go')]),
          const NoDuplicate(),
        );
      },
    );

    test('picks the most recently updated of several matches', () {
      final list = [
        skill(1, 'Dart', updatedAt: DateTime(2026, 1, 1)),
        skill(2, 'dart', updatedAt: DateTime(2026, 3, 1)),
        skill(3, 'DART', updatedAt: DateTime(2026, 2, 1)),
      ];
      expect(SkillDuplicates.find('Dart', list), const DuplicateOf(2));
    });

    test('breaks an updatedAt tie with the higher id', () {
      final list = [skill(4, 'Dart'), skill(9, 'Dart'), skill(6, 'Dart')];
      expect(SkillDuplicates.find('Dart', list), const DuplicateOf(9));
    });

    test('no match is NoDuplicate', () {
      expect(
        SkillDuplicates.find('Rust', [skill(1, 'Dart'), skill(2, 'Go')]),
        const NoDuplicate(),
      );
    });

    test('an empty list is NoDuplicate', () {
      expect(SkillDuplicates.find('Dart', const []), const NoDuplicate());
    });
  });

  group('FindDuplicateSkill', () {
    late FakeSkillRepository skills;
    late FindDuplicateSkill findDuplicate;

    setUp(() {
      skills = FakeSkillRepository();
      findDuplicate = FindDuplicateSkill(skills);
    });

    test('reports the matching visible skill', () async {
      skills.items.add(aSkill(id: 3, name: 'Dart'));

      expect(value(await findDuplicate(' dart ')), const DuplicateOf(3));
    });

    test('reports no duplicate when no name matches', () async {
      skills.items.add(aSkill(id: 3, name: 'Dart'));

      expect(value(await findDuplicate('Go')), const NoDuplicate());
    });

    test('never matches the skill being edited', () async {
      skills.items.add(aSkill(id: 3, name: 'Dart'));

      expect(
        value(await findDuplicate('Dart', excludingId: 3)),
        const NoDuplicate(),
      );
    });

    test('a failed read stays a failure', () async {
      skills.isUnreadable = true;

      expect(
        await findDuplicate('Dart'),
        failsWith(FailureKind.storageUnreadable),
      );
    });
  });
}
