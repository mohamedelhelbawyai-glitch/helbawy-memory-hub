import '../../../core/result.dart';

/// How many certificates the owner has, for screens outside that feature.
abstract interface class CertificateCount {
  /// The current count, then a new one after each change. A failure means the
  /// certificates cannot be read; listen again to retry.
  Stream<Result<int>> watch();
}
