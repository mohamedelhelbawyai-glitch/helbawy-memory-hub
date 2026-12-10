import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/result.dart';
import '../../domain/entities/goal.dart';
import '../../domain/usecases/get_goal.dart';
import '../../domain/usecases/mark_goal_done.dart';
import '../../domain/usecases/set_goal_favorite.dart';
import '../../domain/usecases/set_goal_milestone_done.dart';
import '../../domain/usecases/set_goal_progress.dart';
import '../../domain/usecases/watch_goals.dart';

part 'goal_detail_state.dart';

/// One goal: its progress, milestones, star and the Done question.
class GoalDetailCubit extends Cubit<GoalDetailState> {
  GoalDetailCubit(
    this._id, {
    required this._getGoal,
    required this._watchGoals,
    required this._setFavorite,
    required this._setProgress,
    required this._setMilestoneDone,
    required this._markDone,
  }) : super(const GoalDetailInitialState());

  final int _id;
  final GetGoal _getGoal;
  final WatchGoals _watchGoals;
  final SetGoalFavorite _setFavorite;
  final SetGoalProgress _setProgress;
  final SetGoalMilestoneDone _setMilestoneDone;
  final MarkGoalDone _markDone;
  StreamSubscription<void>? _changes;

  bool _isTogglingFavorite = false;
  bool _isTracking = false;
  bool _isMarkingDone = false;
  int _reads = 0;

  Future<void> load() async {
    _changes ??= _watchGoals().listen((_) => _read());
    if (state is! GoalDetailLoadedState) {
      emit(const GoalDetailLoadingState());
    }
    await _read();
  }

  /// Flips the star at once and puts it back if saving fails.
  Future<void> toggleFavorite() async {
    final current = state;
    if (current is! GoalDetailLoadedState || _isTogglingFavorite) return;
    _isTogglingFavorite = true;
    final isFavorite = !current.goal.isFavorite;
    emit(current.copyWith(goal: current.goal.copyWith(isFavorite: isFavorite)));
    final result = await _setFavorite(_id, isFavorite: isFavorite);
    _isTogglingFavorite = false;
    final latest = state;
    if (result is! Failed || isClosed || latest is! GoalDetailLoadedState) {
      return;
    }
    emit(
      latest.copyWith(
        goal: latest.goal.copyWith(isFavorite: !isFavorite),
        failedAction: GoalDetailAction.favorite,
        actionFailureCount: latest.actionFailureCount + 1,
      ),
    );
  }

  /// Saves the slider value when the thumb is released.
  Future<void> setProgress(double sliderValue) async {
    final current = state;
    if (current is! GoalDetailLoadedState || _isTracking) return;
    final goal = current.goal;
    if (goal.milestones.isNotEmpty || !goal.status.isOpen) return;
    await _track(
      current,
      goal.withSliderProgress(sliderValue),
      () => _setProgress(goal, sliderValue),
    );
  }

  /// Ticks or unticks one milestone and saves the new progress.
  Future<void> setMilestoneDone(int milestoneId, {required bool isDone}) async {
    final current = state;
    if (current is! GoalDetailLoadedState || _isTracking) return;
    final goal = current.goal;
    await _track(
      current,
      goal.withMilestoneDone(milestoneId, isDone: isDone),
      () => _setMilestoneDone(goal, milestoneId, isDone: isDone),
    );
  }

  /// Shows [updated] at once; puts the saved goal back if saving fails.
  Future<void> _track(
    GoalDetailLoadedState current,
    Goal updated,
    Future<Result<Goal>> Function() save,
  ) async {
    _isTracking = true;
    emit(current.copyWith(goal: updated));
    final result = await save();
    _isTracking = false;
    final latest = state;
    if (isClosed || latest is! GoalDetailLoadedState) return;
    switch (result) {
      case Success(:final value) when value.asksToMarkDone:
        emit(latest.copyWith(doneQuestionCount: latest.doneQuestionCount + 1));
      case Success():
        return;
      case Failed():
        emit(
          latest.copyWith(
            goal: latest.goal.copyWith(
              status: current.goal.status,
              progress: current.goal.progress,
              milestones: current.goal.milestones,
            ),
            failedAction: GoalDetailAction.tracking,
            actionFailureCount: latest.actionFailureCount + 1,
          ),
        );
    }
  }

  /// The answer "Mark as Done"; success arrives through the change stream.
  Future<void> markDone() async {
    if (state is! GoalDetailLoadedState || _isMarkingDone) return;
    _isMarkingDone = true;
    final result = await _markDone(_id);
    _isMarkingDone = false;
    final latest = state;
    if (result is! Failed || isClosed || latest is! GoalDetailLoadedState) {
      return;
    }
    emit(
      latest.copyWith(
        failedAction: GoalDetailAction.markDone,
        actionFailureCount: latest.actionFailureCount + 1,
      ),
    );
  }

  /// A reload keeps the failure and question counts on screen.
  Future<void> _read() async {
    final read = ++_reads;
    final result = await _getGoal(_id);
    if (isClosed || read != _reads) return;
    final current = state;
    emit(switch (result) {
      Success(:final value) =>
        current is GoalDetailLoadedState
            ? current.copyWith(goal: value)
            : GoalDetailLoadedState(value),
      Failed(failure: Failure(kind: FailureKind.notFound)) =>
        const GoalDetailNotFoundState(),
      Failed(:final failure) => GoalDetailErrorState(
        message: failure.kind.name,
        exception: failure.exception,
        stackTrace: failure.stackTrace,
      ),
    });
  }

  @override
  Future<void> close() async {
    await _changes?.cancel();
    return super.close();
  }
}
