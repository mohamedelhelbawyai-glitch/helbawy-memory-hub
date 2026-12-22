import '../../../../core/result.dart';
import '../entities/certificate.dart';
import '../entities/certificate_detail.dart';
import '../entities/certificate_draft.dart';

abstract interface class CertificateRepository {
  /// Emits after every change to the stored certificates.
  Stream<void> get changes;

  /// Visible certificates, newest issue date first.
  Future<Result<List<Certificate>>> list();

  Future<Result<int>> count();

  /// A deleted or absent certificate fails with `notFound`.
  Future<Result<CertificateDetail>> find(int id);

  Future<Result<int>> create(CertificateDraft draft);

  /// Stores the draft over a visible certificate. A replaced or removed file is
  /// deleted once the change is stored.
  Future<Result<void>> update(int id, CertificateDraft draft);

  /// Hides a certificate, keeping its values and file.
  Future<Result<void>> delete(int id);

  /// Never changes updatedAt.
  Future<Result<void>> setFavorite(int id, {required bool isFavorite});

  /// Shows a deleted certificate again, unchanged.
  Future<Result<void>> restore(int id);
}
