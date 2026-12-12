import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/skills/domain/entities/skill_level.dart';
import 'package:my_hub/features/skills/domain/usecases/find_duplicate_skill.dart';
import 'package:my_hub/features/skills/domain/usecases/get_skill.dart';
import 'package:my_hub/features/skills/domain/usecases/save_new_skill.dart';
import 'package:my_hub/features/skills/domain/usecases/update_skill.dart';
import 'package:my_hub/features/skills/domain/usecases/validate_skill.dart';
import 'package:my_hub/features/skills/presentation/bloc/skill_form_bloc.dart';
import 'package:my_hub/shared/skill_lookup/domain/entities/skill_prefill.dart';

import '../../../support/skill_fakes.dart';

void main() {
  late FakeSkillRepository skills;
  late SkillFormBloc bloc;

  setUp(() {
    skills = FakeSkillRepository();
    bloc = SkillFormBloc(
      getSkill: GetSkill(skills),
      saveNewSkill: SaveNewSkill(skills),
      updateSkill: UpdateSkill(skills),
      validate: const ValidateSkill(),
      findDuplicate: FindDuplicateSkill(skills),
    );
  });

  tearDown(() => bloc.close());

  SkillFormEditingState editing() => bloc.state as SkillFormEditingState;

  Future<void> send(SkillFormEvent event) async {
    bloc.add(event);
    await pumpEventQueue();
  }

  Future<void> type(SkillTextField field, String value) =>
      send(SkillFormTextChangedEvent(field, value));

  test('opens clean as a new Beginner skill with 0 years', () {
    expect(editing().isNew, isTrue);
    expect(editing().draft.level, SkillLevel.beginner);
    expect(editing().draft.yearsOfExperience, 0);
    expect(editing().isDirty, isFalse);
    expect(editing().errors, isEmpty);
  });

  test('the name stops at 80 characters', () async {
    await type(SkillTextField.name, 'x' * 90);
    expect(editing().draft.name, hasLength(80));
    expect(editing().isDirty, isTrue);
  });

  test('level, years, last used, tags and links change the draft', () async {
    await send(const SkillFormLevelChangedEvent(SkillLevel.advanced));
    expect(editing().draft.level, SkillLevel.advanced);

    await send(const SkillFormYearsIncreasedEvent());
    expect(editing().draft.yearsOfExperience, 1);
    await send(const SkillFormYearsIncreasedEvent());
    expect(editing().draft.yearsOfExperience, 2);
    await send(const SkillFormYearsDecreasedEvent());
    expect(editing().draft.yearsOfExperience, 1);

    await send(SkillFormLastUsedChangedEvent(DateTime(2026, 11, 2)));
    expect(editing().draft.lastUsed, DateTime(2026, 11, 2));
    await send(const SkillFormLastUsedChangedEvent(null));
    expect(editing().draft.lastUsed, isNull);

    await send(const SkillFormTagAddedEvent('mobile'));
    expect(editing().draft.tags, ['mobile']);
    await send(const SkillFormTagAddedEvent('Mobile'));
    expect(editing().draft.tags, ['mobile']);
    await send(const SkillFormTagRemovedEvent('mobile'));
    expect(editing().draft.tags, isEmpty);

    final cert1 = aCertificateReference(id: 7);
    final cert2 = aCertificateReference(id: 8);
    await send(SkillFormCertificatesLinkedEvent([cert1, cert2]));
    expect(editing().draft.linkedCertificateIds, {7, 8});
    await send(const SkillFormCertificateUnlinkedEvent(7));
    expect(editing().draft.linkedCertificateIds, {8});
  });

  test('years stay between 0 and 60', () async {
    await send(const SkillFormYearsDecreasedEvent());
    expect(editing().draft.yearsOfExperience, 0);

    for (var step = 0; step < 61; step++) {
      await send(const SkillFormYearsIncreasedEvent());
    }
    expect(editing().draft.yearsOfExperience, 60);
  });

  test('an empty name is refused and nothing saved', () async {
    await send(const SkillFormSaveRequestedEvent());
    expect(editing().errors, {SkillError.nameRequired});
    expect(editing().rejectedSaveCount, 1);
    expect(skills.created, isEmpty);
  });

  test('a duplicate name asks and saves nothing', () async {
    skills.items.add(aSkill(id: 4, name: 'Dart'));
    await type(SkillTextField.name, ' dart ');
    await send(const SkillFormSaveRequestedEvent());
    expect(editing().duplicateQuestionCount, 1);
    expect(editing().duplicateSkillId, 4);
    expect(editing().isSaving, isFalse);
    expect(skills.created, isEmpty);
  });

  test('Save anyway saves without the check', () async {
    skills.items.add(aSkill(id: 4, name: 'Dart'));
    await type(SkillTextField.name, ' dart ');
    await send(const SkillFormSaveRequestedEvent());
    await send(const SkillFormSaveConfirmedEvent());
    expect(bloc.state, isA<SkillFormSavedState>());
    expect((bloc.state as SkillFormSavedState).isNew, isTrue);
    expect(skills.created.length, 1);
  });

  test('no duplicate saves the skill', () async {
    await type(SkillTextField.name, 'Go');
    await send(const SkillFormSaveRequestedEvent());
    expect(bloc.state, isA<SkillFormSavedState>());
    expect((bloc.state as SkillFormSavedState).isNew, isTrue);
    expect(skills.created.single.name, 'Go');
  });

  test('a failed duplicate read keeps the entries', () async {
    skills.isUnreadable = true;
    await type(SkillTextField.name, 'Go');
    await send(const SkillFormSaveRequestedEvent());
    expect(editing().saveFailure, FailureKind.saveFailed);
    expect(editing().saveFailureCount, 1);
    expect(editing().draft.name, 'Go');
    expect(skills.created, isEmpty);
  });

  test('storage full keeps the entries', () async {
    skills.createFailure = FailureKind.storageFull;
    await type(SkillTextField.name, 'Go');
    await send(const SkillFormSaveRequestedEvent());
    expect(editing().saveFailure, FailureKind.storageFull);
    expect(editing().saveFailureCount, 1);
    expect(editing().isSaving, isFalse);
    expect(editing().draft.name, 'Go');
  });

  test('repeated saves and edits while saving are ignored', () async {
    skills.holdSave = Completer();
    await type(SkillTextField.name, 'Go');
    bloc
      ..add(const SkillFormSaveRequestedEvent())
      ..add(const SkillFormSaveRequestedEvent())
      ..add(const SkillFormSaveConfirmedEvent())
      ..add(const SkillFormTextChangedEvent(SkillTextField.name, 'X'));
    await pumpEventQueue();
    expect(editing().isSaving, isTrue);
    expect(editing().draft.name, 'Go');

    skills.holdSave!.complete();
    await pumpEventQueue();
    expect(bloc.state, isA<SkillFormSavedState>());
    expect((bloc.state as SkillFormSavedState).isNew, isTrue);
    expect(skills.created.length, 1);
  });

  test('edits are ignored during the duplicate check', () async {
    skills.holdReads = Completer();
    await type(SkillTextField.name, 'Go');
    await send(const SkillFormSaveRequestedEvent());
    expect(editing().isSaving, isTrue);

    await type(SkillTextField.name, 'X');
    expect(editing().draft.name, 'Go');

    skills.holdReads!.complete();
    await pumpEventQueue();
    expect(bloc.state, isA<SkillFormSavedState>());
  });

  group('prefill', () {
    test('pre-fills name (clamped to 80 runes), notes, and Beginner level with isDirty false until edited', () async {
      final prefilled = SkillFormBloc(
        getSkill: GetSkill(skills),
        saveNewSkill: SaveNewSkill(skills),
        updateSkill: UpdateSkill(skills),
        validate: const ValidateSkill(),
        findDuplicate: FindDuplicateSkill(skills),
        prefill: SkillPrefill(name: 'a' * 95, notes: 'From learning notes'),
      );
      addTearDown(prefilled.close);

      final initial = prefilled.state as SkillFormEditingState;
      expect(initial.isNew, isTrue);
      expect(initial.isDirty, isFalse);
      expect(initial.draft.name, 'a' * 80);
      expect(initial.draft.notes, 'From learning notes');
      expect(initial.draft.level, SkillLevel.beginner);

      prefilled.add(
        const SkillFormTextChangedEvent(SkillTextField.notes, 'Edited notes'),
      );
      await pumpEventQueue();
      expect((prefilled.state as SkillFormEditingState).isDirty, isTrue);

      // Reverting back to the pre-filled value restores isDirty == false.
      prefilled.add(
        const SkillFormTextChangedEvent(
          SkillTextField.notes,
          'From learning notes',
        ),
      );
      await pumpEventQueue();
      expect((prefilled.state as SkillFormEditingState).isDirty, isFalse);
    });
  });
}
