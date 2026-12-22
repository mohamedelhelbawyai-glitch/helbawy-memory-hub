part of 'certificates_list_cubit.dart';

sealed class CertificatesListState extends Equatable {
  const CertificatesListState();

  @override
  List<Object?> get props => [];
}

final class CertificatesListInitialState extends CertificatesListState {
  const CertificatesListInitialState();
}

final class CertificatesListLoadingState extends CertificatesListState {
  const CertificatesListLoadingState();
}

final class CertificatesListEmptyState extends CertificatesListState {
  const CertificatesListEmptyState();
}

final class CertificatesListLoadedState extends CertificatesListState {
  const CertificatesListLoadedState(
    this.certificates, {
    this.query = const CertificateListQuery(),
  });

  final List<Certificate> certificates;
  final CertificateListQuery query;

  List<String> get allTags => CertificateListQuery.tagsOf(certificates);

  CertificatesListLoadedState copyWith({CertificateListQuery? query}) =>
      CertificatesListLoadedState(certificates, query: query ?? this.query);

  @override
  List<Object?> get props => [certificates, query];
}

final class CertificatesListErrorState extends CertificatesListState {
  const CertificatesListErrorState({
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
