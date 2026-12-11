part of 'skill_form_bloc.dart';

sealed class SkillFormState extends Equatable {
  const SkillFormState();

  @override
  List<Object?> get props => [];
}

final class SkillFormLoadingState extends SkillFormState {
  const SkillFormLoadingState();
}

final class SkillFormNotFoundState extends SkillFormState {
  const SkillFormNotFoundState();
}

final class SkillFormLoadErrorState extends SkillFormState {
  const SkillFormLoadErrorState({
    required this.message,
    this.code,
    this.exception,
    this.stackTrace,
    this.isRetryable = true,
  });

  factory SkillFormLoadErrorState.from(Failure failure) =>
      SkillFormLoadErrorState(
        message: 'The skill could not be read',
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

final class SkillFormEditingState extends SkillFormState {
  const SkillFormEditingState({
    required this.draft,
    required this.isNew,
    this.errors = const {},
    this.isDirty = false,
    this.isSaving = false,
    this.saveFailure,
    this.saveFailureCount = 0,
    this.rejectedSaveCount = 0,
    this.duplicateQuestionCount = 0,
    this.duplicateSkillId,
  });

  final SkillDraft draft;
  final bool isNew;
  final Set<SkillError> errors;
  final bool isDirty;

  /// True from the duplicate check until the save ends.
  final bool isSaving;

  /// `storageFull` or `saveFailed`, until the next attempt.
  final FailureKind? saveFailure;
  final int saveFailureCount;

  /// Grows with every Save refused by validation.
  final int rejectedSaveCount;

  /// Grows with every Save stopped because the name is already used.
  final int duplicateQuestionCount;

  /// The skill that already has the name, set with the question.
  final int? duplicateSkillId;

  SkillFormEditingState copyWith({
    SkillDraft? draft,
    Set<SkillError>? errors,
    bool? isDirty,
    bool? isSaving,
    FailureKind? Function()? saveFailure,
    int? saveFailureCount,
    int? rejectedSaveCount,
    int? duplicateQuestionCount,
    int? duplicateSkillId,
  }) => SkillFormEditingState(
    draft: draft ?? this.draft,
    isNew: isNew,
    errors: errors ?? this.errors,
    isDirty: isDirty ?? this.isDirty,
    isSaving: isSaving ?? this.isSaving,
    saveFailure: saveFailure == null ? this.saveFailure : saveFailure(),
    saveFailureCount: saveFailureCount ?? this.saveFailureCount,
    rejectedSaveCount: rejectedSaveCount ?? this.rejectedSaveCount,
    duplicateQuestionCount:
        duplicateQuestionCount ?? this.duplicateQuestionCount,
    duplicateSkillId: duplicateSkillId ?? this.duplicateSkillId,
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
    duplicateQuestionCount,
    duplicateSkillId,
  ];
}

final class SkillFormSavedState extends SkillFormState {
  const SkillFormSavedState({required this.skillId, required this.isNew});

  final int skillId;
  final bool isNew;

  @override
  List<Object?> get props => [skillId, isNew];
}

/// Left without writing: an edit with nothing changed.
final class SkillFormClosedState extends SkillFormState {
  const SkillFormClosedState({required this.skillId});

  final int skillId;

  @override
  List<Object?> get props => [skillId];
}
