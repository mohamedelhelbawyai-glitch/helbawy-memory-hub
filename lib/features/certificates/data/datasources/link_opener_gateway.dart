import 'package:url_launcher/url_launcher.dart';

import '../../../../core/result.dart';
import '../../domain/repositories/link_opener.dart';

typedef LaunchAction = Future<bool> Function(Uri url, {LaunchMode mode});

final class DeviceLinkOpener implements LinkOpener {
  const DeviceLinkOpener([this._launch = launchUrl]);

  final LaunchAction _launch;

  @override
  Future<Result<void>> open(Uri link) =>
      Result.guard(FailureKind.actionFailed, () async {
        final isOpened = await _launch(
          link,
          mode: LaunchMode.externalApplication,
        );
        if (!isOpened) throw StateError('No browser opened the link');
      });
}
