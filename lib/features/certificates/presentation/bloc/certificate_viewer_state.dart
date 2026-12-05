part of 'certificate_viewer_cubit.dart';

sealed class CertificateViewerState extends Equatable {
  const CertificateViewerState();

  @override
  List<Object?> get props => [];
}

final class CertificateViewerLoadingState extends CertificateViewerState {
  const CertificateViewerLoadingState();
}

final class CertificateViewerReadyState extends CertificateViewerState {
  const CertificateViewerReadyState(this.file, this.path);

  final CertificateFile file;
  final String path;

  @override
  List<Object?> get props => [file.relativePath, path];
}

final class CertificateViewerUnreadableState extends CertificateViewerState {
  const CertificateViewerUnreadableState({this.fileName});

  final String? fileName;

  @override
  List<Object?> get props => [fileName];
}

final class CertificateViewerNotFoundState extends CertificateViewerState {
  const CertificateViewerNotFoundState();
}

final class CertificateViewerErrorState extends CertificateViewerState {
  const CertificateViewerErrorState({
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
