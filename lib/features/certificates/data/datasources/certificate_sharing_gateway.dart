import 'dart:ui';

import 'package:share_plus/share_plus.dart';

import '../../../../core/result.dart';
import '../../domain/entities/certificate_file.dart';
import '../../domain/entities/share_origin.dart';
import '../../domain/repositories/certificate_sharing.dart';

typedef ShareAction = Future<ShareResult> Function(ShareParams params);

final class DeviceCertificateSharing implements CertificateSharing {
  const DeviceCertificateSharing([this._share]);

  static const _mimeTypes = {
    CertificateFileKind.pdf: 'application/pdf',
    CertificateFileKind.jpg: 'image/jpeg',
    CertificateFileKind.png: 'image/png',
  };

  final ShareAction? _share;

  @override
  Future<Result<void>> share(
    String path,
    CertificateFileKind kind,
    ShareOrigin? origin,
  ) => Result.guard(FailureKind.actionFailed, () async {
    final share = _share ?? SharePlus.instance.share;
    await share(
      ShareParams(
        files: [XFile(path, mimeType: _mimeTypes[kind])],
        sharePositionOrigin: origin == null
            ? null
            : Rect.fromLTWH(
                origin.left,
                origin.top,
                origin.width,
                origin.height,
              ),
      ),
    );
  });
}
