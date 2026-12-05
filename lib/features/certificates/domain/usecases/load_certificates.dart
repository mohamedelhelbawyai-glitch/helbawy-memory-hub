import '../../../../core/result.dart';
import '../entities/certificate.dart';
import '../repositories/certificate_repository.dart';

/// The visible certificates, in list order.
final class LoadCertificates {
  const LoadCertificates(this._certificates);

  final CertificateRepository _certificates;

  Future<Result<List<Certificate>>> call() => _certificates.list();
}
