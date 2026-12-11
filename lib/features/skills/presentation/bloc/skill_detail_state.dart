part of 'skill_detail_cubit.dart';

sealed class SkillDetailState extends Equatable {
  const SkillDetailState();

  @override
  List<Object?> get props => [];
}

final class SkillDetailInitialState extends SkillDetailState {
  const SkillDetailInitialState();
}

final class SkillDetailLoadingState extends SkillDetailState {
  const SkillDetailLoadingState();
}

final class SkillDetailLoadedState extends SkillDetailState {
  const SkillDetailLoadedState(this.detail, {this.actionFailureCount = 0});

  final SkillDetail detail;

  /// Grows with every failed action, so the UI can report each one.
  final int actionFailureCount;

  SkillDetailLoadedState copyWith({
    SkillDetail? detail,
    int? actionFailureCount,
  }) => SkillDetailLoadedState(
    detail ?? this.detail,
    actionFailureCount: actionFailureCount ?? this.actionFailureCount,
  );

  @override
  List<Object?> get props => [detail, actionFailureCount];
}

final class SkillDetailNotFoundState extends SkillDetailState {
  const SkillDetailNotFoundState();
}

final class SkillDetailErrorState extends SkillDetailState {
  const SkillDetailErrorState({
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
