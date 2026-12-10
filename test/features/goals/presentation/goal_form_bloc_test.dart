import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/goals/domain/usecases/check_past_target_date.dart';
import 'package:my_hub/features/goals/domain/usecases/get_goal.dart';
import 'package:my_hub/features/goals/domain/usecases/mark_goal_done.dart';
import 'package:my_hub/features/goals/domain/usecases/save_new_goal.dart';
import 'package:my_hub/features/goals/domain/usecases/update_goal.dart';
import 'package:my_hub/features/goals/domain/usecases/validate_goal.dart';
import 'package:my_hub/features/goals/presentation/bloc/goal_form_bloc.dart';
import 'package:my_hub/shared/goal_overview/domain/entities/goal_status.dart';

import '../../../support/fakes.dart';
import '../../../support/goal_fakes.dart';

void main() {
  late FakeGoalRepository goals;
  late GoalFormBloc bloc;

  setUp(() {
    goals = FakeGoalRepository();
    bloc = GoalFormBloc(
      getGoal: GetGoal(goals),
      saveNewGoal: SaveNewGoal(goals),
      updateGoal: UpdateGoal(goals),
      markDone: MarkGoalDone(goals),
      validate: const ValidateGoal(),
      checkPastTargetDate: const CheckPastTargetDate(),
      clock: TestClock().call,
    );
  });

  tearDown(() => bloc.close());

  GoalFormEditingState editing() => bloc.state as GoalFormEditingState;

  Future<void> send(GoalFormEvent event) async {
    bloc.add(event);
    await pumpEventQueue();
  }

  Future<void> type(GoalTextField field, String value) =>
      send(GoalFormTextChangedEvent(field, value));

  Future<void> addMilestone(String title, {bool isDone = false}) async {
    await send(const GoalFormMilestoneAddedEvent());
    final key = editing().draft.milestones.last.key;
    await send(GoalFormMilestoneTitleChangedEvent(key, title));
    if (isDone) {
      await send(GoalFormMilestoneDoneChangedEvent(key, isDone: true));
    }
  }

  Future<void> askDoneQuestion() async {
    await type(GoalTextField.title, 'Read');
    await addMilestone('One', isDone: true);
    await send(const GoalFormSaveRequestedEvent());
  }

  const save = GoalFormSaveRequestedEvent();

  test('opens clean as a new Planned goal at 0%', () {
    expect(editing().isNew, isTrue);
    expect(editing().draft.status, GoalStatus.planned);
    expect(editing().draft.progress, 0);
    expect(editing().isDirty, isFalse);
    expect(editing().errors, isEmpty);
  });

  test('the title stops at 80 characters', () async {
    await type(GoalTextField.title, 'x' * 90);
    expect(editing().draft.title, hasLength(80));
    expect(editing().isDirty, isTrue);
  });

  test('fields, date and tags change the draft', () async {
    await type(GoalTextField.whyItMatters, 'Focus');
    await type(GoalTextField.area, 'Personal');
    await send(GoalFormTargetDateChangedEvent(DateTime(2027)));
    await send(const GoalFormTagAddedEvent('#books'));
    expect(editing().draft.whyItMatters, 'Focus');
    expect(editing().draft.area, 'Personal');
    expect(editing().draft.targetDate, DateTime(2027));
    expect(editing().draft.tags, ['books']);
  });

  test('an empty title is refused and nothing is saved', () async {
    await send(save);
    expect(editing().errors, {GoalError.titleRequired});
    expect(editing().rejectedSaveCount, 1);
    expect(goals.created, isEmpty);
  });

  test('a past date asks first and saves nothing', () async {
    await type(GoalTextField.title, 'Read');
    await send(GoalFormTargetDateChangedEvent(DateTime(2026, 12, 4)));
    await send(save);
    expect(editing().pastDateQuestionCount, 1);
    expect(goals.created, isEmpty);
  });

  test('Save anyway saves a past date', () async {
    await type(GoalTextField.title, 'Read');
    await send(GoalFormTargetDateChangedEvent(DateTime(2026, 12, 4)));
    await send(save);
    await send(const GoalFormSaveConfirmedEvent());
    expect(goals.created.single.targetDate, DateTime(2026, 12, 4));
    expect(bloc.state, isA<GoalFormSavedState>());
  });

  test('a valid goal is saved as Planned', () async {
    await type(GoalTextField.title, 'Read');
    await send(save);
    expect(
      bloc.state,
      const GoalFormSavedState(
        goalId: 100,
        status: GoalStatus.planned,
        isNew: true,
      ),
    );
    expect(goals.created.single.title, 'Read');
  });

  test('ticked milestones save In progress with their share', () async {
    await type(GoalTextField.title, 'Read');
    await addMilestone('One', isDone: true);
    await addMilestone('Two');
    await send(save);
    expect(goals.created.single.progress, 50);
    expect(goals.created.single.status, GoalStatus.inProgress);
    expect(
      bloc.state,
      const GoalFormSavedState(
        goalId: 100,
        status: GoalStatus.inProgress,
        isNew: true,
      ),
    );
  });

  test('a save at 100% asks to mark it done', () async {
    await askDoneQuestion();
    expect(
      bloc.state,
      const GoalFormDoneQuestionState(
        goalId: 100,
        status: GoalStatus.inProgress,
      ),
    );
    expect(goals.created, hasLength(1));
  });

  test('accepting marks the saved goal done', () async {
    await askDoneQuestion();
    await send(const GoalFormMarkDoneAcceptedEvent());
    expect(goals.markedDone, [100]);
    expect(
      bloc.state,
      const GoalFormSavedState(
        goalId: 100,
        status: GoalStatus.done,
        isNew: true,
      ),
    );
  });

  test('declining keeps the saved status', () async {
    await askDoneQuestion();
    await send(const GoalFormMarkDoneDeclinedEvent());
    expect(goals.markedDone, isEmpty);
    expect(
      bloc.state,
      const GoalFormSavedState(
        goalId: 100,
        status: GoalStatus.inProgress,
        isNew: true,
      ),
    );
  });

  test('a failed mark done still ends saved, with the failure', () async {
    await askDoneQuestion();
    goals.markDoneFailure = FailureKind.saveFailed;
    await send(const GoalFormMarkDoneAcceptedEvent());
    expect(
      bloc.state,
      const GoalFormSavedState(
        goalId: 100,
        status: GoalStatus.inProgress,
        isNew: true,
        markDoneFailed: true,
      ),
    );
  });

  for (final kind in [FailureKind.storageFull, FailureKind.saveFailed]) {
    test('a $kind save keeps every entry', () async {
      await type(GoalTextField.title, 'Read');
      goals.createFailure = kind;
      await send(save);
      expect(editing().saveFailure, kind);
      expect(editing().saveFailureCount, 1);
      expect(editing().isSaving, isFalse);
      expect(editing().draft.title, 'Read');
    });
  }

  test('a second save and field changes are ignored while saving', () async {
    await type(GoalTextField.title, 'Read');
    goals.holdSave = Completer();
    await send(save);
    expect(editing().isSaving, isTrue);
    await send(save);
    await type(GoalTextField.title, 'Other');
    goals.holdSave!.complete();
    await pumpEventQueue();
    expect(goals.created, hasLength(1));
    expect(goals.created.single.title, 'Read');
  });
}
