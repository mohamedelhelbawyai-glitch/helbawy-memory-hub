import '../entities/certificate_draft.dart';

enum CertificateError {
  titleMissing,
  issuerMissing,
  issueDateMissing,
  expiryBeforeIssue,
  linkInvalid,
}

/// Everything that stops a draft from being saved.
final class ValidateCertificate {
  const ValidateCertificate();

  Set<CertificateError> call(CertificateDraft draft) {
    final values = draft.trimmed;
    final issued = values.issueDate;
    final expires = values.expiryDate;
    return {
      if (values.title.isEmpty) CertificateError.titleMissing,
      if (values.issuer.isEmpty) CertificateError.issuerMissing,
      if (issued == null) CertificateError.issueDateMissing,
      if (issued != null && expires != null && expires.isBefore(issued))
        CertificateError.expiryBeforeIssue,
      if (values.verificationLink.isNotEmpty &&
          !_isWebLink(values.verificationLink))
        CertificateError.linkInvalid,
    };
  }

  bool _isWebLink(String link) {
    if (link.contains(RegExp(r'\s'))) return false;
    if (!link.startsWith(RegExp('https?://', caseSensitive: false))) {
      return false;
    }
    return Uri.tryParse(link)?.host.contains('.') ?? false;
  }
}
