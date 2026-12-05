enum CertificateFileKind { pdf, jpg, png }

/// The app's own copy of an attached file.
final class CertificateFile {
  const CertificateFile({
    required this.relativePath,
    required this.name,
    required this.kind,
    required this.sizeBytes,
  });

  static const maxSizeBytes = 20 * 1024 * 1024;

  /// Relative to the app's file store.
  final String relativePath;
  final String name;
  final CertificateFileKind kind;
  final int sizeBytes;
}
