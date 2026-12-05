import '../../../../core/result.dart';
import '../entities/certificate_file.dart';
import '../entities/share_origin.dart';

abstract interface class CertificateSharing {
  /// Offers the file, and nothing else, to the system's share sheet.
  Future<Result<void>> share(
    String path,
    CertificateFileKind kind,
    ShareOrigin? origin,
  );
}
