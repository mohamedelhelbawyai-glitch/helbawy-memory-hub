import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/clock.dart';
import '../../../../core/result.dart';
import '../../../../shared/goal_overview/domain/entities/goal_status.dart';
import '../../domain/entities/goal.dart';
import '../../domain/entities/goal_draft.dart';
import '../../domain/usecases/check_past_target_date.dart';
import '../../domain/usecases/get_goal.dart';
import '../../domain/usecases/mark_goal_done.dart';
import '../../domain/usecases/save_new_goal.dart';
import '../../domain/usecases/update_goal.dart';
import '../../domain/usecases/validate_goal.dart';

part 'goal_form_event.dart';
part 'goal_form_state.dart';

/// Entering a new goal, or editing the one with [goalId], which starts loading on
/// [GoalFormStartedEvent]. Saving asks first about a target date that has passed,
/// and after a save at 100% whether the goal is done.
class GoalFormBloc extends Bloc<GoalFormEvent, GoalFormState> {
  GoalFormBloc({
    required this._getGoal,
    required this._saveNewGoal,
    required this._updateGoal,
    required this._markDone,
    required this._validate,
    required this._checkPastTargetDate,
    required this._clock,
    this.goalId,
  }) : super(
         goalId == null
             ? const GoalFormEditingState(draft: GoalDraft(), isNew: true)
             : const GoalFormLoadingState(),
       ) {
    on<GoalFormStartedEvent>(_onStarted);
    on<GoalFormTextChangedEvent>(_onTextChanged);
    on<GoalFormTargetDateChangedEvent>(
      (event, emit) => _change(emit, (d) => d.withTargetDate(event.date)),
    );
    on<GoalFormMilestoneAddedEvent>(
      (event, emit) =>
          _change(emit, (d) => d.withMilestoneAdded(++_lastMilestoneKey)),
    );
    on<GoalFormMilestoneTitleChangedEvent>(
      (event, emit) =>
          _change(emit, (d) => d.withMilestoneTitle(event.key, event.title)),
    );
    on<GoalFormMilestoneDoneChangedEvent>(
      (event, emit) => _change(
        emit,
        (d) => d.withMilestoneDone(event.key, isDone: event.isDone),
      ),
    );
    on<GoalFormMilestoneRemovedEvent>(
      (event, emit) => _change(emit, (d) => d.withMilestoneRemoved(event.key)),
    );
    on<GoalFormMilestoneMovedEvent>(
      (event, emit) => _change(
        emit,
        (d) => d.withMilestoneMoved(from: event.from, to: event.to),
      ),
    );
    on<GoalFormTagAddedEvent>(
      (event, emit) => _change(emit, (d) => d.withTag(event.tag)),
    );
    on<GoalFormTagRemovedEvent>(
      (event, emit) => _change(emit, (d) => d.withoutTag(event.tag)),
    );
    on<GoalFormStatusChangedEvent>(
      (event, emit) => _change(emit, (d) => d.withStatus(event.status)),
    );
    on<GoalFormProgressChangedEvent>(
      (event, emit) => _change(emit, (d) => d.withSliderProgress(event.value)),
    );
    on<GoalFormSaveRequestedEvent>(_onSaveRequested);
    on<GoalFormSaveConfirmedEvent>(_onSaveConfirmed);
    on<GoalFormMarkDoneAcceptedEvent>(_onMarkDoneAccepted);
    on<GoalFormMarkDoneDeclinedEvent>(_onMarkDoneDeclined);
  }

  final int? goalId;
  final GetGoal _getGoal;
  final SaveNewGoal _saveNewGoal;
  final UpdateGoal _updateGoal;
  final MarkGoalDone _markDone;
  final ValidateGoal _validate;
  final CheckPastTargetDate _checkPastTargetDate;
  final Clock _clock;

  /// What the form opened with; a difference is a change worth keeping.
  GoalDraft _opening = const GoalDraft();
  bool _hasAttemptedSave = false;
  bool _isMarkingDone = false;
  int _lastMilestoneKey = 0;

  bool get _isNew => goalId == null;

  GoalFormEditingState? get _editing => switch (state) {
    final GoalFormEditingState editing => editing,
    _ => null,
  };

  Future<void> _onStarted(
    GoalFormStartedEvent event,
    Emitter<GoalFormState> emit,
  ) async {
    final id = goalId;
    if (id == null || _editing != null) return;
    emit(const GoalFormLoadingState());
    switch (await _getGoal(id)) {
      case Success(value: final goal):
        _opening = GoalDraft.of(goal);
        _lastMilestoneKey = _largestMilestoneId(goal);
        emit(GoalFormEditingState(draft: _opening, isNew: false));
      case Failed(failure: Failure(kind: FailureKind.notFound)):
        emit(const GoalFormNotFoundState());
      case Failed(:final failure):
        emit(GoalFormLoadErrorState.from(failure));
    }
  }

  static int _largestMilestoneId(Goal goal) => goal.milestones.fold(
    0,
    (largest, milestone) => milestone.id > largest ? milestone.id : largest,
  );

  void _onTextChanged(
    GoalFormTextChangedEvent event,
    Emitter<GoalFormState> emit,
  ) {
    final value = event.value;
    _change(
      emit,
      (draft) => switch (event.field) {
        GoalTextField.title => draft.copyWith(
          title: GoalDraft.limitTitle(value),
        ),
        GoalTextField.whyItMatters => draft.copyWith(whyItMatters: value),
        GoalTextField.area => draft.copyWith(area: value),
      },
    );
  }

  /// Ignored while saving, so what is stored is what is on screen.
  void _change(
    Emitter<GoalFormState> emit,
    GoalDraft Function(GoalDraft draft) edit,
  ) {
    final editing = _editing;
    if (editing == null || editing.isSaving) return;
    emit(_withDraft(editing, edit(editing.draft)));
  }

  GoalFormEditingState _withDraft(
    GoalFormEditingState editing,
    GoalDraft draft,
  ) => editing.copyWith(
    draft: draft,
    errors: _hasAttemptedSave ? _validate(draft) : const {},
    isDirty: draft != _opening,
  );

  Future<void> _onSaveRequested(
    GoalFormSaveRequestedEvent event,
    Emitter<GoalFormState> emit,
  ) async {
    final editing = _readyToSave(emit);
    if (editing == null) return;
    if (!_isNew && !editing.isDirty) {
      emit(GoalFormClosedState(goalId: goalId));
      return;
    }
    if (_isPastDateUnconfirmed(editing.draft)) {
      emit(
        editing.copyWith(
          pastDateQuestionCount: editing.pastDateQuestionCount + 1,
        ),
      );
      return;
    }
    await _save(editing, emit);
  }

  Future<void> _onSaveConfirmed(
    GoalFormSaveConfirmedEvent event,
    Emitter<GoalFormState> emit,
  ) async {
    final editing = _readyToSave(emit);
    if (editing == null) return;
    await _save(editing, emit);
  }

  /// The form when it can be saved now. A refused save shows its errors.
  GoalFormEditingState? _readyToSave(Emitter<GoalFormState> emit) {
    final editing = _editing;
    if (editing == null || editing.isSaving) return null;
    _hasAttemptedSave = true;
    final errors = _validate(editing.draft);
    if (errors.isEmpty) return editing.copyWith(errors: errors);
    emit(
      editing.copyWith(
        errors: errors,
        rejectedSaveCount: editing.rejectedSaveCount + 1,
      ),
    );
    return null;
  }

  bool _isPastDateUnconfirmed(GoalDraft draft) {
    final now = _clock();
    return _checkPastTargetDate(
      draft,
      opening: _isNew ? null : _opening,
      today: DateTime(now.year, now.month, now.day),
    );
  }

  Future<void> _save(
    GoalFormEditingState editing,
    Emitter<GoalFormState> emit,
  ) async {
    final saving = editing.copyWith(isSaving: true, saveFailure: () => null);
    emit(saving);
    final saved = saving.draft.resolvedForSave();
    switch (await _store(saving.draft)) {
      case Success(value: final id):
        emit(
          saved.asksToMarkDone
              ? GoalFormDoneQuestionState(goalId: id, status: saved.status)
              : GoalFormSavedState(
                  goalId: id,
                  status: saved.status,
                  isNew: _isNew,
                ),
        );
      case Failed(failure: Failure(kind: FailureKind.notFound)):
        emit(const GoalFormNotFoundState());
      case Failed(:final failure):
        emit(
          saving.copyWith(
            isSaving: false,
            saveFailure: () => failure.kind,
            saveFailureCount: saving.saveFailureCount + 1,
          ),
        );
    }
  }

  /// Stores the form and completes with the goal's id.
  Future<Result<int>> _store(GoalDraft draft) async {
    final id = goalId;
    if (id == null) return _saveNewGoal(draft);
    return switch (await _updateGoal(id, draft)) {
      Success() => Success(id),
      Failed(:final failure) => Failed(failure),
    };
  }

  /// The goal is already saved, so a failure here still ends the form.
  Future<void> _onMarkDoneAccepted(
    GoalFormMarkDoneAcceptedEvent event,
    Emitter<GoalFormState> emit,
  ) async {
    final question = state;
    if (question is! GoalFormDoneQuestionState || _isMarkingDone) return;
    _isMarkingDone = true;
    final result = await _markDone(question.goalId);
    emit(switch (result) {
      Success() => GoalFormSavedState(
        goalId: question.goalId,
        status: GoalStatus.done,
        isNew: _isNew,
      ),
      Failed() => GoalFormSavedState(
        goalId: question.goalId,
        status: question.status,
        isNew: _isNew,
        markDoneFailed: true,
      ),
    });
  }

  void _onMarkDoneDeclined(
    GoalFormMarkDoneDeclinedEvent event,
    Emitter<GoalFormState> emit,
  ) {
    final question = state;
    if (question is! GoalFormDoneQuestionState || _isMarkingDone) return;
    emit(
      GoalFormSavedState(
        goalId: question.goalId,
        status: question.status,
        isNew: _isNew,
      ),
    );
  }
}
