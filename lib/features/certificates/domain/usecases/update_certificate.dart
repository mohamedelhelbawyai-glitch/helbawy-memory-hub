import '../../../../core/result.dart';
import '../entities/certificate_draft.dart';
import '../repositories/certificate_repository.dart';

/// Stores the changes to a certificate that passed validation.
final class UpdateCertificate {
  const UpdateCertificate(this._certificates);

  final CertificateRepository _certificates;

  Future<Result<void>> call(int id, CertificateDraft draft) =>
      _certificates.update(id, draft.trimmed);
}
