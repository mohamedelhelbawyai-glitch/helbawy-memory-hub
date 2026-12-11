import '../../../../core/result.dart';
import '../../../../shared/certificate_lookup/domain/entities/certificate_reference.dart';
import '../../../../shared/certificate_lookup/domain/repositories/certificate_lookup.dart';

/// The certificates a skill can be linked to: every visible one. Presentation
/// sets the order.
final class LoadLinkableCertificates {
  const LoadLinkableCertificates(this._certificates);

  final CertificateLookup _certificates;

  Future<Result<List<CertificateReference>>> call() =>
      _certificates.listVisible();
}
