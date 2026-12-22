part of 'linkable_certificates_cubit.dart';

sealed class LinkableCertificatesState extends Equatable {
  const LinkableCertificatesState();

  @override
  List<Object?> get props => [];
}

final class LinkableCertificatesInitialState extends LinkableCertificatesState {
  const LinkableCertificatesInitialState();
}

final class LinkableCertificatesLoadingState extends LinkableCertificatesState {
  const LinkableCertificatesLoadingState();
}

final class LinkableCertificatesEmptyState extends LinkableCertificatesState {
  const LinkableCertificatesEmptyState();
}

final class LinkableCertificatesLoadedState extends LinkableCertificatesState {
  const LinkableCertificatesLoadedState(this.certificates);

  final List<CertificateReference> certificates;

  @override
  List<Object?> get props => [certificates];
}

final class LinkableCertificatesErrorState extends LinkableCertificatesState {
  const LinkableCertificatesErrorState({
    required this.message,
    this.code,
    this.exception,
    this.stackTrace,
    this.isRetryable = true,
  });

  final String message;
  final int? code;
  final Object? exception;
  final StackTrace? stackTrace;
  final bool isRetryable;

  @override
  List<Object?> get props => [message, code, exception, isRetryable];
}
