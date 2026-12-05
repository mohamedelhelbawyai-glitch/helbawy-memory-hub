import 'certificate.dart';

/// Whether the attached file can be opened right now.
sealed class FileCondition {
  const FileCondition();
}

final class NoFile extends FileCondition {
  const NoFile();
}

final class ReadyFile extends FileCondition {
  const ReadyFile(this.path);

  /// Absolute, valid for this run of the app.
  final String path;
}

/// The file is missing or damaged.
final class UnavailableFile extends FileCondition {
  const UnavailableFile();
}

final class CertificateDetail {
  const CertificateDetail(this.certificate, this.fileCondition);

  final Certificate certificate;
  final FileCondition fileCondition;
}
