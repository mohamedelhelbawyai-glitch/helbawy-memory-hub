import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/skills/domain/entities/skill_level.dart';
import 'package:my_hub/features/skills/domain/entities/skill_list_query.dart';
import 'package:my_hub/features/skills/domain/usecases/load_skills.dart';
import 'package:my_hub/features/skills/domain/usecases/set_skill_favorite.dart';
import 'package:my_hub/features/skills/domain/usecases/watch_skills.dart';
import 'package:my_hub/features/skills/presentation/bloc/skills_list_cubit.dart';

import '../../../support/skill_fakes.dart';

void main() {
  late FakeSkillRepository skills;
  late SkillsListCubit cubit;
  late List<SkillsListState> states;

  setUp(() {
    skills = FakeSkillRepository();
    cubit = SkillsListCubit(
      loadSkills: LoadSkills(skills),
      watchSkills: WatchSkills(skills),
      setFavorite: SetSkillFavorite(skills),
    );
    states = [];
    cubit.stream.listen(states.add);
  });

  tearDown(() => cubit.close());

  SkillsListLoadedState loaded() => cubit.state as SkillsListLoadedState;

  test('goes from initial through loading to loaded', () async {
    expect(cubit.state, isA<SkillsListInitialState>());

    await cubit.load();
    await pumpEventQueue();

    expect(states, [
      isA<SkillsListLoadingState>(),
      isA<SkillsListLoadedState>(),
    ]);
    expect(loaded().isEmpty, isTrue);
  });

  test('shows a read failure, never emptiness, and retries', () async {
    skills.isUnreadable = true;
    await cubit.load();
    expect(cubit.state, isA<SkillsListErrorState>());

    skills.isUnreadable = false;
    await cubit.load();

    expect(cubit.state, isA<SkillsListLoadedState>());
    expect(skills.listeners, 1);
  });

  test('a background reload keeps the query and the failure count', () async {
    skills.items.add(aSkill(id: 1));
    await cubit.load();
    skills.favoriteFailure = FailureKind.saveFailed;
    await cubit.toggleFavorite(1);
    cubit.applyQuery(const SkillListQuery(favoritesOnly: true));
    skills.items.add(aSkill(id: 2));
    skills.notifyChanged();
    await pumpEventQueue();

    expect(loaded().query.favoritesOnly, isTrue);
    expect(loaded().actionFailureCount, 1);
    expect(loaded().skills.length, 2);
  });

  test('only the latest read is shown', () async {
    skills.items.add(aSkill(id: 1));
    final hold = skills.holdReads = Completer<void>();
    final loading = cubit.load();
    skills.items.add(aSkill(id: 2));
    skills.notifyChanged();
    await pumpEventQueue();
    hold.complete();
    await loading;
    await pumpEventQueue();

    expect(states.whereType<SkillsListLoadedState>(), hasLength(1));
    expect(loaded().skills, hasLength(2));
  });

  test('toggleFavorite stars at once without reordering', () async {
    skills.items.addAll([
      aSkill(id: 1, updatedAt: DateTime(2026, 12, 1)),
      aSkill(id: 2, updatedAt: DateTime(2026, 12, 5)),
    ]);
    await cubit.load();
    await cubit.toggleFavorite(1);

    expect(loaded().skills.map((s) => s.id), [2, 1]);
    expect(loaded().skills.last.isFavorite, isTrue);
    expect(
      skills.items.firstWhere((skill) => skill.id == 1).isFavorite,
      isTrue,
    );
  });

  test('toggleFavorite reverts and counts a failure', () async {
    skills.items.add(aSkill(id: 1));
    await cubit.load();
    skills.favoriteFailure = FailureKind.saveFailed;
    await cubit.toggleFavorite(1);

    expect(loaded().skills.single.isFavorite, isFalse);
    expect(loaded().actionFailureCount, 1);
  });

  test('toggleFavorite ignores a second tap while saving', () async {
    skills.items.add(aSkill(id: 1));
    await cubit.load();
    final hold = skills.holdFavorite = Completer<void>();

    final first = cubit.toggleFavorite(1);
    final second = cubit.toggleFavorite(1);
    await pumpEventQueue();
    expect(loaded().skills.single.isFavorite, isTrue);

    hold.complete();
    await Future.wait([first, second]);

    expect(loaded().skills.single.isFavorite, isTrue);
    expect(skills.items.single.isFavorite, isTrue);
  });

  group('query', () {
    const full = SkillListQuery(
      levels: {SkillLevel.beginner, SkillLevel.advanced},
      favoritesOnly: true,
      tags: {'mobile', 'web'},
      sort: SkillSort.lastUsed,
    );

    setUp(() async {
      await cubit.load();
      cubit.applyQuery(full);
    });

    test('removeLevel drops one level', () {
      cubit.removeLevel(SkillLevel.beginner);
      expect(loaded().query.levels, {SkillLevel.advanced});
    });

    test('removeTag drops one tag', () {
      cubit.removeTag('web');
      expect(loaded().query.tags, {'mobile'});
    });

    test('removeFavoritesOnly turns favorites off', () {
      cubit.removeFavoritesOnly();
      expect(loaded().query.favoritesOnly, isFalse);
    });

    test('resetSort goes back to Name A to Z', () {
      cubit.resetSort();
      expect(loaded().query.sort, SkillSort.nameAToZ);
      expect(loaded().query.levels, full.levels);
    });

    test('clearAll removes filters and sort', () {
      cubit.clearAll();
      expect(loaded().query, const SkillListQuery());
    });
  });

  test('stops listening when closed', () async {
    await cubit.load();
    await cubit.close();

    expect(skills.listeners, 0);
  });
}
