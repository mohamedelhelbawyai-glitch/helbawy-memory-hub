part of 'certificate_detail_cubit.dart';

enum CertificateAction { share, openLink, favorite }

sealed class CertificateDetailState extends Equatable {
  const CertificateDetailState();

  @override
  List<Object?> get props => [];
}

final class CertificateDetailInitialState extends CertificateDetailState {
  const CertificateDetailInitialState();
}

final class CertificateDetailLoadingState extends CertificateDetailState {
  const CertificateDetailLoadingState();
}

final class CertificateDetailLoadedState extends CertificateDetailState {
  const CertificateDetailLoadedState(
    this.detail, {
    this.failedAction,
    this.actionFailureCount = 0,
  });

  final CertificateDetail detail;
  final CertificateAction? failedAction;

  /// Grows with every failed action, so the UI can report each one.
  final int actionFailureCount;

  CertificateDetailLoadedState copyWith({
    CertificateDetail? detail,
    CertificateAction? failedAction,
    int? actionFailureCount,
  }) => CertificateDetailLoadedState(
    detail ?? this.detail,
    failedAction: failedAction ?? this.failedAction,
    actionFailureCount: actionFailureCount ?? this.actionFailureCount,
  );

  @override
  List<Object?> get props => [detail, failedAction, actionFailureCount];
}

final class CertificateDetailNotFoundState extends CertificateDetailState {
  const CertificateDetailNotFoundState();
}

final class CertificateDetailErrorState extends CertificateDetailState {
  const CertificateDetailErrorState({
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
