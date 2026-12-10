part of 'goals_list_cubit.dart';

sealed class GoalsListState extends Equatable {
  const GoalsListState();

  @override
  List<Object?> get props => [];
}

final class GoalsListInitialState extends GoalsListState {
  const GoalsListInitialState();
}

final class GoalsListLoadingState extends GoalsListState {
  const GoalsListLoadingState();
}

/// Every visible goal and what the list shows of them. "No goals", "empty
/// tab" and "no matches" are read from the getters.
final class GoalsListLoadedState extends GoalsListState {
  const GoalsListLoadedState(
    this.goals, {
    this.query = const GoalListQuery(),
    this.actionFailureCount = 0,
  });

  final List<Goal> goals;
  final GoalListQuery query;

  /// Grows with every failed action, so the UI can report each one.
  final int actionFailureCount;

  Map<GoalStatus, int> get counts => GoalListQuery.countByStatus(goals);
  List<Goal> get shown => query.select(goals);
  List<String> get allTags => GoalListQuery.tagsOf(goals);
  bool get isEmpty => goals.isEmpty;
  bool get isTabEmpty => counts[query.status] == 0;

  GoalsListLoadedState copyWith({
    List<Goal>? goals,
    GoalListQuery? query,
    int? actionFailureCount,
  }) => GoalsListLoadedState(
    goals ?? this.goals,
    query: query ?? this.query,
    actionFailureCount: actionFailureCount ?? this.actionFailureCount,
  );

  @override
  List<Object?> get props => [goals, query, actionFailureCount];
}

final class GoalsListErrorState extends GoalsListState {
  const GoalsListErrorState({
    required this.message,
    this.code,
    this.exception,
    this.stackTrace,
    this.isRetryable = true,
  });

  /// Localization key of the failure; the UI translates it.
  final String message;
  final int? code;
  final Object? exception;
  final StackTrace? stackTrace;
  final bool isRetryable;

  @override
  List<Object?> get props => [message, code, exception, isRetryable];
}
