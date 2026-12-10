part of 'home_goals_cubit.dart';

sealed class HomeGoalsState extends Equatable {
  const HomeGoalsState();

  @override
  List<Object?> get props => [];
}

final class HomeGoalsInitialState extends HomeGoalsState {
  const HomeGoalsInitialState();
}

final class HomeGoalsLoadingState extends HomeGoalsState {
  const HomeGoalsLoadingState();
}

final class HomeGoalsEmptyState extends HomeGoalsState {
  const HomeGoalsEmptyState();
}

final class HomeGoalsLoadedState extends HomeGoalsState {
  const HomeGoalsLoadedState(this.count);

  final int count;

  @override
  List<Object?> get props => [count];
}

final class HomeGoalsErrorState extends HomeGoalsState {
  const HomeGoalsErrorState({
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
