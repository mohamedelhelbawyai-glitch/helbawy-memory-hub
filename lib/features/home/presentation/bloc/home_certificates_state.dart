part of 'home_certificates_cubit.dart';

sealed class HomeCertificatesState extends Equatable {
  const HomeCertificatesState();

  @override
  List<Object?> get props => [];
}

final class HomeCertificatesInitialState extends HomeCertificatesState {
  const HomeCertificatesInitialState();
}

final class HomeCertificatesLoadingState extends HomeCertificatesState {
  const HomeCertificatesLoadingState();
}

final class HomeCertificatesEmptyState extends HomeCertificatesState {
  const HomeCertificatesEmptyState();
}

final class HomeCertificatesLoadedState extends HomeCertificatesState {
  const HomeCertificatesLoadedState(this.count);

  final int count;

  @override
  List<Object?> get props => [count];
}

final class HomeCertificatesErrorState extends HomeCertificatesState {
  const HomeCertificatesErrorState({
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
