import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/skills/domain/entities/skill_level.dart';
import 'package:my_hub/features/skills/domain/usecases/find_duplicate_skill.dart';
import 'package:my_hub/features/skills/domain/usecases/get_skill.dart';
import 'package:my_hub/features/skills/domain/usecases/save_new_skill.dart';
import 'package:my_hub/features/skills/domain/usecases/update_skill.dart';
import 'package:my_hub/features/skills/domain/usecases/validate_skill.dart';
import 'package:my_hub/features/skills/presentation/bloc/skill_form_bloc.dart';

import '../../../support/skill_fakes.dart';

void main() {
  late FakeSkillRepository skills;
  late SkillFormBloc bloc;

  SkillFormBloc buildBloc({int? skillId}) => SkillFormBloc(
    getSkill: GetSkill(skills),
    saveNewSkill: SaveNewSkill(skills),
    updateSkill: UpdateSkill(skills),
    validate: const ValidateSkill(),
    findDuplicate: FindDuplicateSkill(skills),
    skillId: skillId,
  );

  setUp(() {
    skills = FakeSkillRepository()
      ..items.add(
        aSkill(
          name: 'Dart',
          category: 'Programming',
          level: SkillLevel.intermediate,
          tags: ['mobile'],
        ),
      )
      ..links[1] = [aCertificateReference()];
    bloc = buildBloc(skillId: 1);
  });

  tearDown(() => bloc.close());

  SkillFormEditingState editing() => bloc.state as SkillFormEditingState;

  Future<void> send(SkillFormEvent event) async {
    bloc.add(event);
    await pumpEventQueue();
  }

  Future<void> start() => send(const SkillFormStartedEvent());

  Future<void> type(SkillTextField field, String value) =>
      send(SkillFormTextChangedEvent(field, value));

  test('starts loading and fills every field and link', () async {
    expect(bloc.state, isA<SkillFormLoadingState>());
    await start();
    expect(editing().isNew, isFalse);
    expect(editing().draft.name, 'Dart');
    expect(editing().draft.category, 'Programming');
    expect(editing().draft.level, SkillLevel.intermediate);
    expect(editing().draft.tags, ['mobile']);
    expect(editing().draft.linkedCertificateIds, {7});
    expect(editing().isDirty, isFalse);
  });

  test('an unknown skill is not found', () async {
    await bloc.close();
    bloc = buildBloc(skillId: 9);
    await start();
    expect(bloc.state, isA<SkillFormNotFoundState>());
  });

  test('a read error can be retried', () async {
    skills.isUnreadable = true;
    await start();
    expect(bloc.state, isA<SkillFormLoadErrorState>());
    skills.isUnreadable = false;
    await start();
    expect(bloc.state, isA<SkillFormEditingState>());
  });

  test('saving with no change closes without writing', () async {
    await start();
    await send(const SkillFormSaveRequestedEvent());
    expect(bloc.state, const SkillFormClosedState(skillId: 1));
    expect(skills.updated, isEmpty);
  });

  test('a links-only change is saved', () async {
    await start();
    await send(
      SkillFormCertificatesLinkedEvent([
        aCertificateReference(id: 7),
        aCertificateReference(id: 8),
      ]),
    );
    expect(editing().isDirty, isTrue);
    await send(const SkillFormSaveRequestedEvent());
    expect(bloc.state, const SkillFormSavedState(isNew: false, skillId: 1));
    expect(skills.updated.single.$2.linkedCertificateIds, {7, 8});
  });

  test('an unchanged name skips the duplicate check', () async {
    skills.items.add(aSkill(id: 2, name: 'Go'));
    await start();
    await send(SkillFormLevelChangedEvent(SkillLevel.advanced));
    skills.isUnreadable = true;
    await send(const SkillFormSaveRequestedEvent());
    expect(bloc.state, isA<SkillFormSavedState>());
  });

  test('a rename to another skill asks', () async {
    skills.items.add(aSkill(id: 2, name: 'Go'));
    await start();
    await type(SkillTextField.name, 'go');
    await send(const SkillFormSaveRequestedEvent());
    expect(editing().duplicateQuestionCount, 1);
    expect(editing().duplicateSkillId, 2);
  });

  test('a case-only rename of its own name is not a duplicate', () async {
    await start();
    await type(SkillTextField.name, 'DART');
    await send(const SkillFormSaveRequestedEvent());
    expect(bloc.state, const SkillFormSavedState(isNew: false, skillId: 1));
  });

  test('a cleared name is refused', () async {
    await start();
    await type(SkillTextField.name, '');
    await send(const SkillFormSaveRequestedEvent());
    expect(editing().errors, {SkillError.nameRequired});
    expect(skills.updated, isEmpty);
  });

  test('only links removed in the form are unlinked', () async {
    await start();
    await send(SkillFormCertificateUnlinkedEvent(7));
    await send(const SkillFormSaveRequestedEvent());
    expect(skills.updated.single.$3, {7});
  });

  test('a skill deleted meanwhile is gone on save', () async {
    await start();
    await send(SkillFormLevelChangedEvent(SkillLevel.advanced));
    skills.updateFailure = FailureKind.notFound;
    await send(const SkillFormSaveRequestedEvent());
    expect(bloc.state, isA<SkillFormNotFoundState>());
  });

  test('a save failure keeps the entries', () async {
    await start();
    await type(SkillTextField.name, 'Go');
    skills.updateFailure = FailureKind.saveFailed;
    await send(const SkillFormSaveRequestedEvent());
    expect(editing().saveFailure, FailureKind.saveFailed);
    expect(editing().saveFailureCount, 1);
    expect(editing().draft.name, 'Go');
  });
}
