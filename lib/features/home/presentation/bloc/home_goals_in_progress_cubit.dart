import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/result.dart';
import '../../../../shared/goal_overview/domain/entities/goal_summary.dart';
import '../../../../shared/goal_overview/domain/repositories/goals_in_progress.dart';

part 'home_goals_in_progress_state.dart';

/// The newest-updated goals in progress shown on Home, with their stars.
class HomeGoalsInProgressCubit extends Cubit<HomeGoalsInProgressState> {
  HomeGoalsInProgressCubit(this._goals)
    : super(const HomeGoalsInProgressInitialState());

  final GoalsInProgress _goals;
  final Set<int> _togglingIds = {};
  StreamSubscription<Result<List<GoalSummary>>>? _subscription;

  /// How many goals Home shows.
  static const shown = 3;

  /// Follows the goals in progress. Also the retry after an error.
  void load() {
    emit(const HomeGoalsInProgressLoadingState());
    // The old subscription is silent from this call on.
    unawaited(_subscription?.cancel());
    _subscription = _goals
        .watch(limit: shown)
        .listen((result) => emit(_stateOf(result)));
  }

  /// Flips the star at once and puts it back if saving fails.
  Future<void> toggleFavorite(int goalId) async {
    final current = state;
    if (current is! HomeGoalsInProgressLoadedState) return;
    final goal = current.goals.where((goal) => goal.id == goalId).firstOrNull;
    if (goal == null || !_togglingIds.add(goalId)) return;
    final isFavorite = !goal.isFavorite;
    emit(
      current.copyWith(goals: _withFavorite(current.goals, goalId, isFavorite)),
    );
    final result = await _goals.setFavorite(goalId, isFavorite: isFavorite);
    _togglingIds.remove(goalId);
    final latest = state;
    if (isClosed ||
        result is! Failed ||
        latest is! HomeGoalsInProgressLoadedState) {
      return;
    }
    emit(
      latest.copyWith(
        goals: _withFavorite(latest.goals, goalId, !isFavorite),
        actionFailureCount: latest.actionFailureCount + 1,
      ),
    );
  }

  List<GoalSummary> _withFavorite(
    List<GoalSummary> goals,
    int goalId,
    bool isFavorite,
  ) => [
    for (final goal in goals)
      goal.id == goalId ? goal.copyWith(isFavorite: isFavorite) : goal,
  ];

  HomeGoalsInProgressState _stateOf(Result<List<GoalSummary>> result) {
    final current = state;
    return switch (result) {
      Success(value: []) => const HomeGoalsInProgressEmptyState(),
      Success(:final value) => HomeGoalsInProgressLoadedState(
        value,
        actionFailureCount: current is HomeGoalsInProgressLoadedState
            ? current.actionFailureCount
            : 0,
      ),
      Failed(:final failure) => HomeGoalsInProgressErrorState(
        message: failure.kind.name,
        exception: failure.exception,
        stackTrace: failure.stackTrace,
      ),
    };
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
