import '../repositories/certificate_repository.dart';

/// Tells when stored certificates changed.
final class WatchCertificates {
  const WatchCertificates(this._certificates);

  final CertificateRepository _certificates;

  Stream<void> call() => _certificates.changes;
}
