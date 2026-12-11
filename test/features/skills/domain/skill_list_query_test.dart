import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/features/skills/domain/entities/name_order.dart';
import 'package:my_hub/features/skills/domain/entities/skill.dart';
import 'package:my_hub/features/skills/domain/entities/skill_groups.dart';
import 'package:my_hub/features/skills/domain/entities/skill_level.dart';
import 'package:my_hub/features/skills/domain/entities/skill_list_query.dart';

Skill skill(
  int id,
  String name, {
  String? category,
  SkillLevel level = SkillLevel.beginner,
  bool isFavorite = false,
  List<String> tags = const [],
  DateTime? lastUsed,
  DateTime? updatedAt,
}) => Skill(
  id: id,
  name: name,
  category: category,
  level: level,
  yearsOfExperience: 0,
  lastUsed: lastUsed,
  notes: null,
  isFavorite: isFavorite,
  tags: tags,
  createdAt: DateTime(2026),
  updatedAt: updatedAt ?? DateTime(2026),
);

List<String?> headingsOf(List<SkillGroup> groups) => [
  for (final group in groups) group.category,
];

List<int> idsOf(SkillGroup group) => [for (final it in group.skills) it.id];

void main() {
  const all = SkillListQuery();

  group('matches', () {
    test('levels match any of the chosen levels', () {
      const query = SkillListQuery(
        levels: {SkillLevel.beginner, SkillLevel.advanced},
      );

      expect(query.matches(skill(1, 'a')), isTrue);
      expect(
        query.matches(skill(2, 'b', level: SkillLevel.intermediate)),
        isFalse,
      );
      expect(query.matches(skill(3, 'c', level: SkillLevel.advanced)), isTrue);
    });

    test('tags match any chosen key, ignoring case', () {
      const query = SkillListQuery(tags: {'mobile', 'web'});

      expect(query.matches(skill(1, 'a', tags: ['Mobile'])), isTrue);
      expect(query.matches(skill(2, 'b', tags: ['backend'])), isFalse);
      expect(query.matches(skill(3, 'c')), isFalse);
    });

    test('favorites only keeps favorites', () {
      const query = SkillListQuery(favoritesOnly: true);

      expect(query.matches(skill(1, 'a', isFavorite: true)), isTrue);
      expect(query.matches(skill(2, 'b')), isFalse);
    });

    test('all three filters must hold together', () {
      const query = SkillListQuery(
        levels: {SkillLevel.advanced},
        tags: {'mobile'},
        favoritesOnly: true,
      );
      final match = skill(
        1,
        'a',
        level: SkillLevel.advanced,
        tags: ['mobile'],
        isFavorite: true,
      );

      expect(query.matches(match), isTrue);
      expect(query.matches(match.copyWith(isFavorite: false)), isFalse);
      expect(
        query.matches(skill(2, 'b', tags: ['mobile'], isFavorite: true)),
        isFalse,
      );
    });

    test('no filters match everything', () {
      expect(all.matches(skill(1, 'a')), isTrue);
    });
  });

  group('groupsOf', () {
    test('groups categories that differ only in case and outer spaces', () {
      final groups = all.groupsOf([
        skill(1, 'Dart', category: 'Programming'),
        skill(2, 'Go', category: ' programming '),
      ], NameOrder.latinFirst);

      expect(groups, hasLength(1));
      expect(idsOf(groups.single), [1, 2]);
    });

    test('the heading is the spelling of the most recently updated skill', () {
      final groups = all.groupsOf([
        skill(1, 'Dart', category: 'programming', updatedAt: DateTime(2026, 1)),
        skill(2, 'Go', category: ' Programming ', updatedAt: DateTime(2026, 3)),
      ], NameOrder.latinFirst);

      expect(groups.single.category, 'Programming');
    });

    test('groups are in name order with "No category" last', () {
      final skills = [
        skill(1, 'a'),
        skill(2, 'b', category: 'تصميم'),
        skill(3, 'c', category: 'Programming'),
        skill(4, 'd', category: 'Design'),
        skill(5, 'e', category: '  '),
      ];

      expect(headingsOf(all.groupsOf(skills, NameOrder.latinFirst)), [
        'Design',
        'Programming',
        'تصميم',
        null,
      ]);
      expect(headingsOf(all.groupsOf(skills, NameOrder.arabicFirst)), [
        'تصميم',
        'Design',
        'Programming',
        null,
      ]);
    });

    test('groups without a matching skill are hidden', () {
      const query = SkillListQuery(favoritesOnly: true);

      final groups = query.groupsOf([
        skill(1, 'a', category: 'Design'),
        skill(2, 'b', category: 'Programming', isFavorite: true),
      ], NameOrder.latinFirst);

      expect(headingsOf(groups), ['Programming']);
    });

    test('name A to Z inside a group, ties newest update then higher id', () {
      final groups = all.groupsOf([
        skill(1, 'beta'),
        skill(2, 'Alpha', updatedAt: DateTime(2026, 1)),
        skill(3, 'alpha', updatedAt: DateTime(2026, 2)),
        skill(4, 'ALPHA', updatedAt: DateTime(2026, 2)),
      ], NameOrder.latinFirst);

      expect(idsOf(groups.single), [4, 3, 2, 1]);
    });

    test('last used puts the newest first and skills without one last', () {
      const query = SkillListQuery(sort: SkillSort.lastUsed);

      final groups = query.groupsOf([
        skill(1, 'a'),
        skill(2, 'b', lastUsed: DateTime(2026, 1, 1)),
        skill(3, 'c', lastUsed: DateTime(2026, 6, 1)),
        skill(4, 'b2', lastUsed: DateTime(2026, 1, 1)),
      ], NameOrder.latinFirst);

      expect(idsOf(groups.single), [3, 2, 4, 1]);
    });
  });

  test('matchCount counts the skills that pass the filters', () {
    const query = SkillListQuery(levels: {SkillLevel.advanced});

    expect(
      query.matchCount([
        skill(1, 'a', level: SkillLevel.advanced),
        skill(2, 'b'),
        skill(3, 'c', level: SkillLevel.advanced),
      ]),
      2,
    );
  });

  group('activeCount', () {
    test('is 0 for the defaults', () {
      expect(all.activeCount, 0);
    });

    test('counts each level, each tag, favorites and a non-default sort', () {
      const query = SkillListQuery(
        levels: {SkillLevel.beginner, SkillLevel.advanced},
        tags: {'mobile'},
        favoritesOnly: true,
        sort: SkillSort.lastUsed,
      );

      expect(query.activeCount, 5);
    });
  });

  group('changes', () {
    const busy = SkillListQuery(
      levels: {SkillLevel.beginner, SkillLevel.advanced},
      tags: {'mobile', 'web'},
      favoritesOnly: true,
      sort: SkillSort.lastUsed,
    );

    test('cleared goes back to the defaults', () {
      expect(busy.cleared(), all);
    });

    test('withoutLevel drops one level', () {
      expect(busy.withoutLevel(SkillLevel.beginner).levels, {
        SkillLevel.advanced,
      });
    });

    test('withoutTag drops one tag', () {
      expect(busy.withoutTag('web').tags, {'mobile'});
    });

    test('withoutFavoritesOnly drops the favorites filter', () {
      expect(busy.withoutFavoritesOnly().favoritesOnly, isFalse);
    });

    test('withDefaultSort sorts by name again', () {
      expect(busy.withDefaultSort().sort, SkillSort.nameAToZ);
    });

    test('each change keeps the other filters', () {
      expect(busy.withDefaultSort().activeCount, busy.activeCount - 1);
    });
  });

  group('tagOptionsOf', () {
    test('merges case variants with the most recent spelling', () {
      final options = SkillListQuery.tagOptionsOf([
        skill(1, 'a', tags: ['mobile'], updatedAt: DateTime(2026, 1)),
        skill(2, 'b', tags: ['Mobile'], updatedAt: DateTime(2026, 4)),
      ], NameOrder.latinFirst);

      expect(options, [const SkillTagOption(key: 'mobile', label: 'Mobile')]);
    });

    test('orders the options by name order', () {
      final skills = [
        skill(1, 'a', tags: ['web', 'ويب', 'api']),
      ];

      expect(
        [
          for (final option in SkillListQuery.tagOptionsOf(
            skills,
            NameOrder.arabicFirst,
          ))
            option.label,
        ],
        ['ويب', 'api', 'web'],
      );
    });
  });
}
