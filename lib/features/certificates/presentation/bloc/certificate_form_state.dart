part of 'certificate_form_bloc.dart';

enum AttachProblem { tooLarge, badType, cameraDenied, failed }

sealed class CertificateFormState extends Equatable {
  const CertificateFormState();

  @override
  List<Object?> get props => [];
}

final class CertificateFormLoadingState extends CertificateFormState {
  const CertificateFormLoadingState();
}

final class CertificateFormNotFoundState extends CertificateFormState {
  const CertificateFormNotFoundState();
}

final class CertificateFormLoadErrorState extends CertificateFormState {
  const CertificateFormLoadErrorState({
    required this.message,
    this.code,
    this.exception,
    this.stackTrace,
    this.isRetryable = true,
  });

  factory CertificateFormLoadErrorState.from(Failure failure) =>
      CertificateFormLoadErrorState(
        message: 'The certificate could not be read',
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

final class CertificateFormEditingState extends CertificateFormState {
  const CertificateFormEditingState({
    required this.draft,
    this.errors = const {},
    this.attachProblem,
    this.isAttaching = false,
    this.isSaving = false,
    this.saveFailure,
    this.saveFailureCount = 0,
    this.rejectedSaveCount = 0,
    this.isDirty = false,
  });

  final CertificateDraft draft;
  final Set<CertificateError> errors;
  final AttachProblem? attachProblem;
  final bool isAttaching;
  final bool isSaving;

  /// `storageFull` or `saveFailed`, until the next attempt.
  final FailureKind? saveFailure;
  final int saveFailureCount;

  /// Grows with every Save refused by validation.
  final int rejectedSaveCount;
  final bool isDirty;

  bool get isBusy => isAttaching || isSaving;

  CertificateFormEditingState copyWith({
    CertificateDraft? draft,
    Set<CertificateError>? errors,
    AttachProblem? Function()? attachProblem,
    bool? isAttaching,
    bool? isSaving,
    FailureKind? Function()? saveFailure,
    int? saveFailureCount,
    int? rejectedSaveCount,
    bool? isDirty,
  }) => CertificateFormEditingState(
    draft: draft ?? this.draft,
    errors: errors ?? this.errors,
    attachProblem: attachProblem == null ? this.attachProblem : attachProblem(),
    isAttaching: isAttaching ?? this.isAttaching,
    isSaving: isSaving ?? this.isSaving,
    saveFailure: saveFailure == null ? this.saveFailure : saveFailure(),
    saveFailureCount: saveFailureCount ?? this.saveFailureCount,
    rejectedSaveCount: rejectedSaveCount ?? this.rejectedSaveCount,
    isDirty: isDirty ?? this.isDirty,
  );

  @override
  List<Object?> get props => [
    draft,
    errors,
    attachProblem,
    isAttaching,
    isSaving,
    saveFailure,
    saveFailureCount,
    rejectedSaveCount,
    isDirty,
  ];
}

final class CertificateFormSavedState extends CertificateFormState {
  const CertificateFormSavedState();
}
