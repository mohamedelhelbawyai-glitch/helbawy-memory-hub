part of 'goal_form_bloc.dart';

sealed class GoalFormState extends Equatable {
  const GoalFormState();

  @override
  List<Object?> get props => [];
}

final class GoalFormLoadingState extends GoalFormState {
  const GoalFormLoadingState();
}

final class GoalFormNotFoundState extends GoalFormState {
  const GoalFormNotFoundState();
}

final class GoalFormLoadErrorState extends GoalFormState {
  const GoalFormLoadErrorState({
    required this.message,
    this.code,
    this.exception,
    this.stackTrace,
    this.isRetryable = true,
  });

  factory GoalFormLoadErrorState.from(Failure failure) =>
      GoalFormLoadErrorState(
        message: 'The goal could not be read',
        exception: failure.exception,
        stackTrace: failure.stackTrace,
      );

  final String message;
  final int? code;
  final Object? exception;
  final StackTrace? stackTrace;
  final bool isRetryable;

  @override
  List<Object?> get props => [message, code, exception, isRetryable];
}

final class GoalFormEditingState extends GoalFormState {
  const GoalFormEditingState({
    required this.draft,
    required this.isNew,
    this.errors = const {},
    this.isDirty = false,
    this.isSaving = false,
    this.saveFailure,
    this.saveFailureCount = 0,
    this.rejectedSaveCount = 0,
    this.pastDateQuestionCount = 0,
  });

  final GoalDraft draft;
  final bool isNew;
  final Set<GoalError> errors;
  final bool isDirty;
  final bool isSaving;

  /// `storageFull` or `saveFailed`, until the next attempt.
  final FailureKind? saveFailure;
  final int saveFailureCount;

  /// Grows with every Save refused by validation.
  final int rejectedSaveCount;

  /// Grows with every Save stopped to ask about a past target date.
  final int pastDateQuestionCount;

  GoalFormEditingState copyWith({
    GoalDraft? draft,
    Set<GoalError>? errors,
    bool? isDirty,
    bool? isSaving,
    FailureKind? Function()? saveFailure,
    int? saveFailureCount,
    int? rejectedSaveCount,
    int? pastDateQuestionCount,
  }) => GoalFormEditingState(
    draft: draft ?? this.draft,
    isNew: isNew,
    errors: errors ?? this.errors,
    isDirty: isDirty ?? this.isDirty,
    isSaving: isSaving ?? this.isSaving,
    saveFailure: saveFailure == null ? this.saveFailure : saveFailure(),
    saveFailureCount: saveFailureCount ?? this.saveFailureCount,
    rejectedSaveCount: rejectedSaveCount ?? this.rejectedSaveCount,
    pastDateQuestionCount: pastDateQuestionCount ?? this.pastDateQuestionCount,
  );

  @override
  List<Object?> get props => [
    draft,
    isNew,
    errors,
    isDirty,
    isSaving,
    saveFailure,
    saveFailureCount,
    rejectedSaveCount,
    pastDateQuestionCount,
  ];
}

/// The goal is saved at 100% but not Done; asks whether to mark it done.
final class GoalFormDoneQuestionState extends GoalFormState {
  const GoalFormDoneQuestionState({required this.goalId, required this.status});

  final int goalId;

  /// The status the goal was saved with.
  final GoalStatus status;

  @override
  List<Object?> get props => [goalId, status];
}

final class GoalFormSavedState extends GoalFormState {
  const GoalFormSavedState({
    required this.goalId,
    required this.status,
    required this.isNew,
    this.markDoneFailed = false,
  });

  final int goalId;
  final GoalStatus status;
  final bool isNew;

  /// Marking it done failed; the goal itself is saved.
  final bool markDoneFailed;

  @override
  List<Object?> get props => [goalId, status, isNew, markDoneFailed];
}

/// Left without writing: an edit with nothing changed.
final class GoalFormClosedState extends GoalFormState {
  const GoalFormClosedState({this.goalId});

  final int? goalId;

  @override
  List<Object?> get props => [goalId];
}
