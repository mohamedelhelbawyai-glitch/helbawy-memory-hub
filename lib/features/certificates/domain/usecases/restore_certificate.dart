import '../../../../core/result.dart';
import '../repositories/certificate_repository.dart';

final class RestoreCertificate {
  const RestoreCertificate(this._certificates);

  final CertificateRepository _certificates;

  Future<Result<void>> call(int id) => _certificates.restore(id);
}
