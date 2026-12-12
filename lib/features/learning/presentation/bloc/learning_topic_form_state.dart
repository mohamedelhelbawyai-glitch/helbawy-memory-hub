part of 'learning_topic_form_bloc.dart';

sealed class LearningTopicFormState extends Equatable {
  const LearningTopicFormState();

  @override
  List<Object?> get props => [];
}

final class LearningTopicFormLoadingState extends LearningTopicFormState {
  const LearningTopicFormLoadingState();
}

final class LearningTopicFormNotFoundState extends LearningTopicFormState {
  const LearningTopicFormNotFoundState();
}

final class LearningTopicFormLoadErrorState extends LearningTopicFormState {
  const LearningTopicFormLoadErrorState({
    required this.message,
    this.code,
    this.exception,
    this.stackTrace,
    this.isRetryable = true,
  });

  factory LearningTopicFormLoadErrorState.from(Failure failure) =>
      LearningTopicFormLoadErrorState(
        message: failure.kind.name,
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

final class LearningTopicFormEditingState extends LearningTopicFormState {
  const LearningTopicFormEditingState({
    required this.draft,
    required this.isNew,
    this.validation = const LearningValidation(),
    this.isDirty = false,
    this.isSaving = false,
    this.saveFailure,
    this.saveFailureCount = 0,
    this.rejectedSaveCount = 0,
  });

  static const _unset = Object();

  final LearningTopicDraft draft;
  final bool isNew;
  final LearningValidation validation;
  final bool isDirty;
  final bool isSaving;

  /// `storageFull` or `saveFailed`, until the next attempt.
  final FailureKind? saveFailure;
  final int saveFailureCount;

  /// Grows with every Save refused by validation.
  final int rejectedSaveCount;

  LearningTopicFormEditingState copyWith({
    LearningTopicDraft? draft,
    LearningValidation? validation,
    bool? isDirty,
    bool? isSaving,
    Object? saveFailure = _unset,
    int? saveFailureCount,
    int? rejectedSaveCount,
  }) => LearningTopicFormEditingState(
    draft: draft ?? this.draft,
    isNew: isNew,
    validation: validation ?? this.validation,
    isDirty: isDirty ?? this.isDirty,
    isSaving: isSaving ?? this.isSaving,
    saveFailure: identical(saveFailure, _unset)
        ? this.saveFailure
        : saveFailure as FailureKind?,
    saveFailureCount: saveFailureCount ?? this.saveFailureCount,
    rejectedSaveCount: rejectedSaveCount ?? this.rejectedSaveCount,
  );

  @override
  List<Object?> get props => [
    draft,
    isNew,
    validation,
    isDirty,
    isSaving,
    saveFailure,
    saveFailureCount,
    rejectedSaveCount,
  ];
}

final class LearningTopicFormSavedState extends LearningTopicFormState {
  const LearningTopicFormSavedState({
    required this.topicId,
    required this.isNew,
    this.offerSkillToken,
  });

  final int topicId;
  final bool isNew;

  /// Non-null when Edit changed stage to `Learned` while unlinked.
  final int? offerSkillToken;

  @override
  List<Object?> get props => [topicId, isNew, offerSkillToken];
}

/// Left without writing: an edit with nothing changed.
final class LearningTopicFormClosedState extends LearningTopicFormState {
  const LearningTopicFormClosedState({required this.topicId});

  final int topicId;

  @override
  List<Object?> get props => [topicId];
}
