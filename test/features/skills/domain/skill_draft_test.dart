import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/features/skills/domain/entities/skill.dart';
import 'package:my_hub/features/skills/domain/entities/skill_detail.dart';
import 'package:my_hub/features/skills/domain/entities/skill_draft.dart';
import 'package:my_hub/features/skills/domain/entities/skill_level.dart';
import 'package:my_hub/shared/certificate_lookup/domain/entities/certificate_reference.dart';

CertificateReference certificate(int id) =>
    CertificateReference(id: id, title: 'Cert $id', issuer: 'Academy');

SkillDraft linkedTo(List<int> ids) =>
    const SkillDraft(name: 'Dart')
        .withLinkedCertificates([for (final id in ids) certificate(id)]);

void main() {
  test('a new draft is Beginner with 0 years', () {
    const draft = SkillDraft();

    expect(draft.level, SkillLevel.beginner);
    expect(draft.yearsOfExperience, 0);
  });

  test('limitName keeps 80 runes in English, Arabic and emoji', () {
    expect(SkillDraft.limitName('a' * 81), 'a' * 80);
    expect(SkillDraft.limitName('ب' * 81).runes.length, 80);
    expect(SkillDraft.limitName('${'a' * 79}😀!'), '${'a' * 79}😀');
  });

  group('years of experience', () {
    test('step by one', () {
      const draft = SkillDraft(yearsOfExperience: 5);

      expect(draft.withYearsIncreased().yearsOfExperience, 6);
      expect(draft.withYearsDecreased().yearsOfExperience, 4);
    });

    test('stay at 0 when decreased from 0', () {
      const draft = SkillDraft();

      expect(draft.canDecreaseYears, isFalse);
      expect(draft.withYearsDecreased().yearsOfExperience, 0);
    });

    test('stay at 60 when increased from 60', () {
      const draft = SkillDraft(yearsOfExperience: 60);

      expect(draft.canIncreaseYears, isFalse);
      expect(draft.withYearsIncreased().yearsOfExperience, 60);
    });

    test('can move both ways between the limits', () {
      const draft = SkillDraft(yearsOfExperience: 30);

      expect(draft.canIncreaseYears, isTrue);
      expect(draft.canDecreaseYears, isTrue);
    });
  });

  group('tags', () {
    test('trim and drop one leading #', () {
      expect(const SkillDraft().withTag('  # mobile ').tags, ['mobile']);
    });

    test('ignore empty input', () {
      expect(const SkillDraft().withTag(' ').withTag('#').tags, isEmpty);
    });

    test('ignore a tag that differs only in case', () {
      final draft = const SkillDraft().withTag('Mobile').withTag('mobile');

      expect(draft.tags, ['Mobile']);
    });

    test('ignore a ninth tag', () {
      var draft = const SkillDraft();
      for (var index = 0; index < 9; index++) {
        draft = draft.withTag('t$index');
      }

      expect(draft.tags, hasLength(SkillDraft.maxTags));
      expect(draft.tags, isNot(contains('t8')));
    });

    test('withoutTag removes it', () {
      final draft = const SkillDraft().withTag('a').withTag('b');

      expect(draft.withoutTag('a').tags, ['b']);
    });
  });

  group('linked certificates', () {
    test('keep one entry per certificate', () {
      final draft = const SkillDraft().withLinkedCertificates([
        certificate(1),
        certificate(2),
        certificate(1),
      ]);

      expect(draft.linkedCertificates, [certificate(1), certificate(2)]);
      expect(draft.linkedCertificateIds, {1, 2});
    });

    test('withoutLinkedCertificate unlinks one', () {
      expect(
        linkedTo([1, 2]).withoutLinkedCertificate(1).linkedCertificateIds,
        {2},
      );
    });

    test('unlinkedSince lists only links absent from the opening set', () {
      final opening = linkedTo([1, 2]);

      expect(linkedTo([2, 3]).unlinkedSince(opening), {1});
    });
  });

  test('of copies every field and the visible links', () {
    final skill = Skill(
      id: 4,
      name: 'Dart',
      category: 'Programming',
      level: SkillLevel.advanced,
      yearsOfExperience: 6,
      lastUsed: DateTime(2026, 5, 1),
      notes: 'Daily',
      isFavorite: true,
      tags: const ['mobile'],
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026, 2),
    );

    expect(
      SkillDraft.of(SkillDetail(skill, [certificate(7)])),
      SkillDraft(
        name: 'Dart',
        category: 'Programming',
        level: SkillLevel.advanced,
        yearsOfExperience: 6,
        lastUsed: DateTime(2026, 5, 1),
        notes: 'Daily',
        tags: const ['mobile'],
        linkedCertificates: [certificate(7)],
      ),
    );
  });

  test('of leaves empty text for a missing category and notes', () {
    final skill = Skill(
      id: 4,
      name: 'Dart',
      category: null,
      level: SkillLevel.beginner,
      yearsOfExperience: 0,
      lastUsed: null,
      notes: null,
      isFavorite: false,
      tags: const [],
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
    );

    final draft = SkillDraft.of(SkillDetail(skill, const []));

    expect(draft.category, '');
    expect(draft.notes, '');
  });

  test('withLastUsed sets and clears the date', () {
    final dated = const SkillDraft().withLastUsed(DateTime(2026, 1, 1));

    expect(dated.lastUsed, DateTime(2026, 1, 1));
    expect(dated.withLastUsed(null).lastUsed, isNull);
  });

  test('nameChangedSince ignores outer spaces', () {
    const opening = SkillDraft(name: 'Dart');

    expect(const SkillDraft(name: ' Dart ').nameChangedSince(opening), isFalse);
    expect(const SkillDraft(name: 'Go').nameChangedSince(opening), isTrue);
  });

  test('resolvedForSave trims name, category and notes', () {
    const draft = SkillDraft(
      name: '  Dart ',
      category: ' Programming ',
      notes: '\n Daily \n',
    );

    expect(
      draft.resolvedForSave(),
      const SkillDraft(name: 'Dart', category: 'Programming', notes: 'Daily'),
    );
  });

  group('equality', () {
    test('treats links as a set of ids in any order', () {
      expect(linkedTo([1, 2]), linkedTo([2, 1]));
      expect(linkedTo([1, 2]).hashCode, linkedTo([2, 1]).hashCode);
    });

    test('a change to the links alone makes drafts unequal', () {
      expect(linkedTo([1]), isNot(linkedTo([1, 2])));
    });

    test('a change to any field makes drafts unequal', () {
      const base = SkillDraft(name: 'Dart');

      expect(base.copyWith(level: SkillLevel.advanced), isNot(base));
      expect(base.withYearsIncreased(), isNot(base));
      expect(base.withTag('mobile'), isNot(base));
      expect(base.copyWith(notes: 'x'), isNot(base));
    });
  });
}
