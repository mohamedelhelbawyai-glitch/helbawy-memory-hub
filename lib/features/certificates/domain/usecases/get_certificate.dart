import '../../../../core/result.dart';
import '../entities/certificate_detail.dart';
import '../repositories/certificate_repository.dart';

/// One certificate with the condition of its file.
final class GetCertificate {
  const GetCertificate(this._certificates);

  final CertificateRepository _certificates;

  Future<Result<CertificateDetail>> call(int id) => _certificates.find(id);
}
