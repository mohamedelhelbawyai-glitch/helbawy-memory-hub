import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/certificates/data/datasources/certificate_sharing_gateway.dart';
import 'package:my_hub/features/certificates/data/datasources/link_opener_gateway.dart';
import 'package:my_hub/features/certificates/domain/entities/certificate_file.dart';
import 'package:my_hub/features/certificates/domain/entities/share_origin.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  final failed = isA<Failed<void>>().having(
    (result) => result.failure.kind,
    'kind',
    FailureKind.actionFailed,
  );

  test('shares the file alone, pointing at the origin', () async {
    late ShareParams shared;
    final sharing = DeviceCertificateSharing((params) async {
      shared = params;
      return const ShareResult('', ShareResultStatus.success);
    });

    final result = await sharing.share(
      '/files/a.pdf',
      CertificateFileKind.pdf,
      const ShareOrigin(left: 1, top: 2, width: 3, height: 4),
    );

    expect(result, isA<Success<void>>());
    expect(shared.files!.single.path, '/files/a.pdf');
    expect(shared.files!.single.mimeType, 'application/pdf');
    expect(shared.text, isNull);
    expect(shared.subject, isNull);
    expect(shared.sharePositionOrigin, const Rect.fromLTWH(1, 2, 3, 4));
  });

  test('a share sheet that fails is reported', () async {
    final sharing = DeviceCertificateSharing((_) => throw Exception('sheet'));

    expect(
      await sharing.share('/a.png', CertificateFileKind.png, null),
      failed,
    );
  });

  test('opens a link in the external browser', () async {
    late (Uri, LaunchMode) launched;
    final opener = DeviceLinkOpener((url, {mode = LaunchMode.platformDefault}) {
      launched = (url, mode);
      return Future.value(true);
    });

    final result = await opener.open(Uri.parse('https://example.com'));

    expect(result, isA<Success<void>>());
    expect(launched, (
      Uri.parse('https://example.com'),
      LaunchMode.externalApplication,
    ));
  });

  for (final throws in [false, true]) {
    test('a browser that ${throws ? 'throws' : 'declines'} fails', () async {
      final opener = DeviceLinkOpener((_, {mode = LaunchMode.platformDefault}) {
        if (throws) throw Exception('browser');
        return Future.value(false);
      });

      expect(await opener.open(Uri.parse('https://example.com')), failed);
    });
  }
}
