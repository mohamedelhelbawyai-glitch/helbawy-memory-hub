part of 'certificate_form_bloc.dart';

enum CertificateTextField {
  title,
  issuer,
  credentialId,
  verificationLink,
  description,
}

sealed class CertificateFormEvent {
  const CertificateFormEvent();
}

/// Loads the certificate being edited; also the retry after a failed load.
final class CertificateFormStartedEvent extends CertificateFormEvent {
  const CertificateFormStartedEvent();
}

final class CertificateFormTextChangedEvent extends CertificateFormEvent {
  const CertificateFormTextChangedEvent(this.field, this.value);

  final CertificateTextField field;
  final String value;
}

final class CertificateFormIssueDateChangedEvent extends CertificateFormEvent {
  const CertificateFormIssueDateChangedEvent(this.date);

  final DateTime? date;
}

final class CertificateFormExpiryDateChangedEvent extends CertificateFormEvent {
  const CertificateFormExpiryDateChangedEvent(this.date);

  final DateTime? date;
}

final class CertificateFormTagAddedEvent extends CertificateFormEvent {
  const CertificateFormTagAddedEvent(this.tag);

  final String tag;
}

final class CertificateFormTagRemovedEvent extends CertificateFormEvent {
  const CertificateFormTagRemovedEvent(this.tag);

  final String tag;
}

final class CertificateFormAttachRequestedEvent extends CertificateFormEvent {
  const CertificateFormAttachRequestedEvent(this.source);

  final AttachSource source;
}

final class CertificateFormFileRemovedEvent extends CertificateFormEvent {
  const CertificateFormFileRemovedEvent();
}

final class CertificateFormSaveRequestedEvent extends CertificateFormEvent {
  const CertificateFormSaveRequestedEvent();
}
