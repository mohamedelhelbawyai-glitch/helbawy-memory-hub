part of 'home_goals_in_progress_cubit.dart';

sealed class HomeGoalsInProgressState extends Equatable {
  const HomeGoalsInProgressState();

  @override
  List<Object?> get props => [];
}

final class HomeGoalsInProgressInitialState extends HomeGoalsInProgressState {
  const HomeGoalsInProgressInitialState();
}

final class HomeGoalsInProgressLoadingState extends HomeGoalsInProgressState {
  const HomeGoalsInProgressLoadingState();
}

final class HomeGoalsInProgressEmptyState extends HomeGoalsInProgressState {
  const HomeGoalsInProgressEmptyState();
}

/// Up to three goals in progress, newest updated first.
final class HomeGoalsInProgressLoadedState extends HomeGoalsInProgressState {
  const HomeGoalsInProgressLoadedState(
    this.goals, {
    this.actionFailureCount = 0,
  });

  final List<GoalSummary> goals;

  /// Grows with every failed action, so the UI can report each one.
  final int actionFailureCount;

  HomeGoalsInProgressLoadedState copyWith({
    List<GoalSummary>? goals,
    int? actionFailureCount,
  }) => HomeGoalsInProgressLoadedState(
    goals ?? this.goals,
    actionFailureCount: actionFailureCount ?? this.actionFailureCount,
  );

  @override
  List<Object?> get props => [goals, actionFailureCount];
}

final class HomeGoalsInProgressErrorState extends HomeGoalsInProgressState {
  const HomeGoalsInProgressErrorState({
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
