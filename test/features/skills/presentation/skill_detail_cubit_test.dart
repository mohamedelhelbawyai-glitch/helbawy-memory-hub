import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/skills/domain/usecases/get_skill.dart';
import 'package:my_hub/features/skills/domain/usecases/set_skill_favorite.dart';
import 'package:my_hub/features/skills/domain/usecases/watch_skills.dart';
import 'package:my_hub/features/skills/presentation/bloc/skill_detail_cubit.dart';

import '../../../support/skill_fakes.dart';

void main() {
  late FakeSkillRepository skills;

  setUp(() {
    skills = FakeSkillRepository()..items.add(aSkill(id: 1));
  });

  SkillDetailCubit build([int id = 1]) {
    final cubit = SkillDetailCubit(
      id,
      getSkill: GetSkill(skills),
      watchSkills: WatchSkills(skills),
      setFavorite: SetSkillFavorite(skills),
    );
    addTearDown(cubit.close);
    return cubit;
  }

  SkillDetailLoadedState loaded(SkillDetailCubit cubit) =>
      cubit.state as SkillDetailLoadedState;

  test('goes from initial through loading to loaded', () async {
    final cubit = build();
    expect(cubit.state, isA<SkillDetailInitialState>());
    final states = <SkillDetailState>[];
    cubit.stream.listen(states.add);

    await cubit.load();
    await pumpEventQueue();

    expect(states, [
      isA<SkillDetailLoadingState>(),
      isA<SkillDetailLoadedState>(),
    ]);
  });

  test('an unknown skill is gone', () async {
    final cubit = build(99);

    await cubit.load();

    expect(cubit.state, isA<SkillDetailNotFoundState>());
  });

  test('a read failure can be retried', () async {
    skills.isUnreadable = true;
    final cubit = build();
    await cubit.load();
    expect(cubit.state, isA<SkillDetailErrorState>());

    skills.isUnreadable = false;
    await cubit.load();

    expect(cubit.state, isA<SkillDetailLoadedState>());
  });

  test('goes to NotFound when the skill disappears', () async {
    final cubit = build();
    await cubit.load();

    skills.items.clear();
    skills.notifyChanged();
    await pumpEventQueue();

    expect(cubit.state, isA<SkillDetailNotFoundState>());
  });

  test('a change shows and hides a linked certificate', () async {
    final cubit = build();
    await cubit.load();

    skills.links[1] = [aCertificateReference(id: 7)];
    skills.notifyChanged();
    await pumpEventQueue();
    expect(loaded(cubit).detail.linkedCertificates.map((it) => it.id), [7]);

    skills.links[1] = [];
    skills.notifyChanged();
    await pumpEventQueue();
    expect(loaded(cubit).detail.linkedCertificates, isEmpty);
  });

  test('a reload keeps the failure count', () async {
    final cubit = build();
    await cubit.load();
    skills.favoriteFailure = FailureKind.saveFailed;
    await cubit.toggleFavorite();
    skills.favoriteFailure = null;
    skills.notifyChanged();
    await pumpEventQueue();
    expect(loaded(cubit).actionFailureCount, 1);
  });

  test('toggleFavorite stars at once and reverts on failure', () async {
    final cubit = build();
    await cubit.load();
    await cubit.toggleFavorite();
    await pumpEventQueue();
    expect(loaded(cubit).detail.skill.isFavorite, isTrue);
    skills.favoriteFailure = FailureKind.saveFailed;
    await cubit.toggleFavorite();
    expect(loaded(cubit).detail.skill.isFavorite, isTrue);
    expect(loaded(cubit).actionFailureCount, 1);
  });

  test('stops listening when closed', () async {
    final cubit = build();
    await cubit.load();
    await cubit.close();
    expect(skills.listeners, 0);
  });
}
