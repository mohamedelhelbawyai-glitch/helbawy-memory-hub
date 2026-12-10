import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/goals/domain/entities/goal.dart';
import 'package:my_hub/features/goals/domain/entities/goal_draft.dart';
import 'package:my_hub/features/goals/domain/entities/goal_milestone.dart';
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
  final opened = DateTime(2026, 12, 5);

  GoalFormBloc buildBloc() => GoalFormBloc(
    goalId: 1,
    getGoal: GetGoal(goals),
    saveNewGoal: SaveNewGoal(goals),
    updateGoal: UpdateGoal(goals),
    markDone: MarkGoalDone(goals),
    validate: const ValidateGoal(),
    checkPastTargetDate: const CheckPastTargetDate(),
    clock: TestClock().call,
  );

  void seed(Goal goal) => goals.items
    ..clear()
    ..add(goal);

  setUp(() {
    goals = FakeGoalRepository();
    seed(
      aGoal(
        id: 1,
        area: 'Personal',
        targetDate: DateTime(2026, 12, 20),
        status: GoalStatus.inProgress,
        progress: 40,
        updatedAt: opened,
      ),
    );
    bloc = buildBloc();
  });

  tearDown(() => bloc.close());

  GoalFormEditingState editing() => bloc.state as GoalFormEditingState;

  Future<void> send(GoalFormEvent event) async {
    bloc.add(event);
    await pumpEventQueue();
  }

  Future<void> open() => send(const GoalFormStartedEvent());

  Future<void> changeArea(String area) =>
      send(GoalFormTextChangedEvent(GoalTextField.area, area));

  const save = GoalFormSaveRequestedEvent();

  test('starts loading the goal', () {
    expect(bloc.state, isA<GoalFormLoadingState>());
  });

  test('opens the saved goal with every field, clean', () async {
    await open();
    expect(editing().isNew, isFalse);
    expect(editing().draft, GoalDraft.of(goals.items.single));
    expect(editing().isDirty, isFalse);
  });

  test('a missing goal is gone', () async {
    goals.items.clear();
    await open();
    expect(bloc.state, isA<GoalFormNotFoundState>());
  });

  test('a read failure can be retried', () async {
    goals.isUnreadable = true;
    await open();
    expect(bloc.state, isA<GoalFormLoadErrorState>());
    goals.isUnreadable = false;
    await open();
    expect(bloc.state, isA<GoalFormEditingState>());
  });

  test('saving without changes closes without writing', () async {
    await open();
    await send(save);
    expect(bloc.state, const GoalFormClosedState(goalId: 1));
    expect(goals.updated, isEmpty);
    expect(goals.items.single.updatedAt, opened);
  });

  test('saving changes updates the goal and its date', () async {
    await open();
    await changeArea('Health');
    await send(save);
    expect(
      bloc.state,
      const GoalFormSavedState(
        goalId: 1,
        status: GoalStatus.inProgress,
        isNew: false,
      ),
    );
    expect(goals.items.single.area, 'Health');
    expect(goals.items.single.updatedAt, isNot(opened));
  });

  test('a cleared title is refused and nothing is written', () async {
    await open();
    await send(const GoalFormTextChangedEvent(GoalTextField.title, ''));
    await send(save);
    expect(editing().errors, {GoalError.titleRequired});
    expect(goals.updated, isEmpty);
  });

  test('an unchanged past date does not ask again', () async {
    seed(aGoal(id: 1, targetDate: DateTime(2026, 11, 1)));
    await open();
    await changeArea('Health');
    await send(save);
    expect(bloc.state, isA<GoalFormSavedState>());
  });

  test('a changed past date asks before saving', () async {
    await open();
    await send(GoalFormTargetDateChangedEvent(DateTime(2026, 11, 2)));
    await send(save);
    expect(editing().pastDateQuestionCount, 1);
    expect(goals.updated, isEmpty);
    await send(const GoalFormSaveConfirmedEvent());
    expect(bloc.state, isA<GoalFormSavedState>());
  });

  test('Done without milestones completes the progress', () async {
    await open();
    await send(const GoalFormStatusChangedEvent(GoalStatus.done));
    expect(editing().draft.status, GoalStatus.done);
    expect(editing().draft.progress, 100);
  });

  test('Done with milestones keeps their share', () async {
    seed(
      aGoal(
        id: 1,
        progress: 50,
        milestones: const [
          GoalMilestone(id: 7, title: 'A', isDone: true),
          GoalMilestone(id: 8, title: 'B', isDone: false),
        ],
      ),
    );
    await open();
    await send(const GoalFormStatusChangedEvent(GoalStatus.done));
    expect(editing().draft.status, GoalStatus.done);
    expect(editing().draft.progress, 50);
  });

  test('the chip chosen after the slider wins', () async {
    seed(aGoal(id: 1, status: GoalStatus.planned, progress: 0));
    await open();
    await send(const GoalFormProgressChangedEvent(40));
    expect(editing().draft.status, GoalStatus.inProgress);
    await send(const GoalFormStatusChangedEvent(GoalStatus.planned));
    expect(editing().draft.status, GoalStatus.planned);
    expect(editing().draft.progress, 40);
  });

  test('leaving Done clears the completion date', () async {
    seed(
      aGoal(
        id: 1,
        status: GoalStatus.done,
        progress: 60,
        completedAt: DateTime(2026, 12, 4),
      ),
    );
    await open();
    await send(const GoalFormStatusChangedEvent(GoalStatus.inProgress));
    await send(save);
    expect(goals.items.single.status, GoalStatus.inProgress);
    expect(goals.items.single.completedAt, isNull);
  });

  test('an abandoned goal can be planned again', () async {
    seed(aGoal(id: 1, status: GoalStatus.abandoned, progress: 20));
    await open();
    await send(const GoalFormStatusChangedEvent(GoalStatus.planned));
    await send(save);
    expect(
      bloc.state,
      const GoalFormSavedState(
        goalId: 1,
        status: GoalStatus.planned,
        isNew: false,
      ),
    );
    expect(goals.items.single.status, GoalStatus.planned);
  });

  test('saving at 100% asks about Done after the save', () async {
    await open();
    await send(const GoalFormProgressChangedEvent(100));
    await send(save);
    expect(
      bloc.state,
      const GoalFormDoneQuestionState(goalId: 1, status: GoalStatus.inProgress),
    );
    expect(goals.updated, hasLength(1));
    await send(const GoalFormMarkDoneAcceptedEvent());
    expect(
      bloc.state,
      const GoalFormSavedState(
        goalId: 1,
        status: GoalStatus.done,
        isNew: false,
      ),
    );
  });

  test('the past-date question comes before the Done question', () async {
    await open();
    await send(GoalFormTargetDateChangedEvent(DateTime(2026, 11, 2)));
    await send(const GoalFormProgressChangedEvent(100));
    await send(save);
    expect(editing().pastDateQuestionCount, 1);
    await send(const GoalFormSaveConfirmedEvent());
    expect(bloc.state, isA<GoalFormDoneQuestionState>());
  });

  test('a goal deleted meanwhile is gone on save', () async {
    await open();
    await changeArea('Health');
    goals.items.clear();
    await send(save);
    expect(bloc.state, isA<GoalFormNotFoundState>());
  });

  test('a failed save keeps the entries', () async {
    await open();
    await changeArea('Health');
    goals.updateFailure = FailureKind.saveFailed;
    await send(save);
    expect(editing().saveFailure, FailureKind.saveFailed);
    expect(editing().saveFailureCount, 1);
    expect(editing().isSaving, isFalse);
    expect(editing().draft.area, 'Health');
    expect(goals.items.single.area, 'Personal');
  });

  test('new milestones get keys above the saved ones', () async {
    seed(
      aGoal(
        id: 1,
        progress: 50,
        milestones: const [
          GoalMilestone(id: 7, title: 'A', isDone: true),
          GoalMilestone(id: 8, title: 'B', isDone: false),
        ],
      ),
    );
    await open();
    await send(const GoalFormMilestoneAddedEvent());
    expect(editing().draft.milestones.last.key, 9);
  });
}
