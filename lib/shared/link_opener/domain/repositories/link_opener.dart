import '../../../../core/result.dart';

abstract interface class LinkOpener {
  /// Opens a web page in the device's browser.
  Future<Result<void>> open(Uri link);
}
