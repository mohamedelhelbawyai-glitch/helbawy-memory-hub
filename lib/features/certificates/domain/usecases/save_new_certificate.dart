import '../../../../core/result.dart';
import '../entities/certificate_draft.dart';
import '../repositories/certificate_repository.dart';

/// Stores a draft that passed validation.
final class SaveNewCertificate {
  const SaveNewCertificate(this._certificates);

  final CertificateRepository _certificates;

  Future<Result<int>> call(CertificateDraft draft) =>
      _certificates.create(draft.trimmed);
}
