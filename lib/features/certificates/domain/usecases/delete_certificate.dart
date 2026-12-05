import '../../../../core/result.dart';
import '../repositories/certificate_repository.dart';

final class DeleteCertificate {
  const DeleteCertificate(this._certificates);

  /// How long a delete can be taken back.
  static const undoWindow = Duration(seconds: 5);

  final CertificateRepository _certificates;

  Future<Result<void>> call(int id) => _certificates.delete(id);
}
