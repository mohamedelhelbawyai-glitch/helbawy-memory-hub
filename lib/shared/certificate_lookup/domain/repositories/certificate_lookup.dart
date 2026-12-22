import '../../../../core/result.dart';
import '../entities/certificate_reference.dart';

/// Read-only access to the owner's certificates, for areas outside that feature.
abstract interface class CertificateLookup {
  /// Emits after every change to stored certificates, including delete and Undo.
  Stream<void> get changes;

  /// Every non-deleted certificate, in no promised order. A failure means the
  /// certificates cannot be read.
  Future<Result<List<CertificateReference>>> listVisible();
}
