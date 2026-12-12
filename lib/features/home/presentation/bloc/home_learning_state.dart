part of 'home_learning_cubit.dart';

sealed class HomeLearningState extends Equatable {
  const HomeLearningState();

  @override
  List<Object?> get props => [];
}

final class HomeLearningInitialState extends HomeLearningState {
  const HomeLearningInitialState();
}

final class HomeLearningLoadingState extends HomeLearningState {
  const HomeLearningLoadingState();
}

final class HomeLearningEmptyState extends HomeLearningState {
  const HomeLearningEmptyState();
}

final class HomeLearningLoadedState extends HomeLearningState {
  const HomeLearningLoadedState(this.count);

  final int count;

  @override
  List<Object?> get props => [count];
}

final class HomeLearningErrorState extends HomeLearningState {
  const HomeLearningErrorState({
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
