import '../../../../core/result.dart';
import '../repositories/certificate_repository.dart';

final class SetCertificateFavorite {
  const SetCertificateFavorite(this._certificates);

  final CertificateRepository _certificates;

  Future<Result<void>> call(int id, {required bool isFavorite}) =>
      _certificates.setFavorite(id, isFavorite: isFavorite);
}
