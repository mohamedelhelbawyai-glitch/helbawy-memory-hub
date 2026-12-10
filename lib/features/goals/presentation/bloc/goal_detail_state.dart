part of 'goal_detail_cubit.dart';

enum GoalDetailAction { favorite, tracking, markDone }

sealed class GoalDetailState extends Equatable {
  const GoalDetailState();

  @override
  List<Object?> get props => [];
}

final class GoalDetailInitialState extends GoalDetailState {
  const GoalDetailInitialState();
}

final class GoalDetailLoadingState extends GoalDetailState {
  const GoalDetailLoadingState();
}

final class GoalDetailLoadedState extends GoalDetailState {
  const GoalDetailLoadedState(
    this.goal, {
    this.failedAction,
    this.actionFailureCount = 0,
    this.doneQuestionCount = 0,
  });

  final Goal goal;
  final GoalDetailAction? failedAction;

  /// Grows with every failed action, so the UI can report each one.
  final int actionFailureCount;

  /// Grows when a saved change leaves the goal at 100% and not Done, so the
  /// UI asks once each time.
  final int doneQuestionCount;

  GoalDetailLoadedState copyWith({
    Goal? goal,
    GoalDetailAction? failedAction,
    int? actionFailureCount,
    int? doneQuestionCount,
  }) => GoalDetailLoadedState(
    goal ?? this.goal,
    failedAction: failedAction ?? this.failedAction,
    actionFailureCount: actionFailureCount ?? this.actionFailureCount,
    doneQuestionCount: doneQuestionCount ?? this.doneQuestionCount,
  );

  @override
  List<Object?> get props => [
    goal,
    failedAction,
    actionFailureCount,
    doneQuestionCount,
  ];
}

final class GoalDetailNotFoundState extends GoalDetailState {
  const GoalDetailNotFoundState();
}

final class GoalDetailErrorState extends GoalDetailState {
  const GoalDetailErrorState({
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
