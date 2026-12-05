import '../../../../core/result.dart';
import '../entities/certificate_file.dart';
import '../entities/share_origin.dart';
import '../repositories/certificate_sharing.dart';

/// Sends an attached file to the share sheet.
final class ShareCertificateFile {
  const ShareCertificateFile(this._sharing);

  final CertificateSharing _sharing;

  Future<Result<void>> call(
    String path,
    CertificateFileKind kind,
    ShareOrigin? origin,
  ) => _sharing.share(path, kind, origin);
}
