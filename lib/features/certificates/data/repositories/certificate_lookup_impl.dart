import '../../../../core/result.dart';
import '../../../../shared/certificate_lookup/domain/entities/certificate_reference.dart';
import '../../../../shared/certificate_lookup/domain/repositories/certificate_lookup.dart';
import '../../domain/repositories/certificate_repository.dart';

final class CertificateLookupImpl implements CertificateLookup {
  const CertificateLookupImpl(this._certificates);

  final CertificateRepository _certificates;

  @override
  Stream<void> get changes => _certificates.changes;

  @override
  Future<Result<List<CertificateReference>>> listVisible() async =>
      switch (await _certificates.list()) {
        Success(:final value) => Success([
          for (final certificate in value)
            CertificateReference(
              id: certificate.id,
              title: certificate.title,
              issuer: certificate.issuer,
            ),
        ]),
        Failed(:final failure) => Failed(failure),
      };
}
