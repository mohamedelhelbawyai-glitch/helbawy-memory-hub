import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/usecases/validate_certificate.dart';
import '../bloc/certificate_form_bloc.dart';

extension CertificateFormMessages on AppLocalizations {
  String certificateError(CertificateError error) => switch (error) {
    CertificateError.titleMissing => titleRequired,
    CertificateError.issuerMissing => issuerRequired,
    CertificateError.issueDateMissing => issueDateRequired,
    CertificateError.expiryBeforeIssue => expiryOrder,
    CertificateError.linkInvalid => badLink,
  };

  String attachProblem(AttachProblem problem) => switch (problem) {
    AttachProblem.tooLarge => fileTooLarge,
    AttachProblem.badType => fileBadType,
    AttachProblem.cameraDenied => cameraOff,
    AttachProblem.failed => attachFailed,
  };
}
