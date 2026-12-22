part of 'home_skills_cubit.dart';

sealed class HomeSkillsState extends Equatable {
  const HomeSkillsState();

  @override
  List<Object?> get props => [];
}

final class HomeSkillsInitialState extends HomeSkillsState {
  const HomeSkillsInitialState();
}

final class HomeSkillsLoadingState extends HomeSkillsState {
  const HomeSkillsLoadingState();
}

final class HomeSkillsEmptyState extends HomeSkillsState {
  const HomeSkillsEmptyState();
}

final class HomeSkillsLoadedState extends HomeSkillsState {
  const HomeSkillsLoadedState(this.count);

  final int count;

  @override
  List<Object?> get props => [count];
}

final class HomeSkillsErrorState extends HomeSkillsState {
  const HomeSkillsErrorState({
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
