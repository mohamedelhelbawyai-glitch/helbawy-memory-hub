import 'certificate.dart';
import 'certificate_file.dart';

/// The file of a certificate being edited.
sealed class DraftAttachment {
  const DraftAttachment();
}

final class NoAttachment extends DraftAttachment {
  const NoAttachment();
}

/// The file a saved certificate already has.
final class StoredAttachment extends DraftAttachment {
  const StoredAttachment(this.file);

  final CertificateFile file;
}

/// A chosen file that belongs to no certificate until a save succeeds.
final class StagedFile extends DraftAttachment {
  const StagedFile(this.file);

  final CertificateFile file;
}

/// The editable values of a certificate.
final class CertificateDraft {
  const CertificateDraft({
    this.title = '',
    this.issuer = '',
    this.issueDate,
    this.expiryDate,
    this.credentialId = '',
    this.verificationLink = '',
    this.description = '',
    this.tags = const [],
    this.attachment = const NoAttachment(),
  });

  /// The values of a stored certificate, ready to edit.
  factory CertificateDraft.of(Certificate certificate) => CertificateDraft(
    title: certificate.title,
    issuer: certificate.issuer,
    issueDate: certificate.issueDate,
    expiryDate: certificate.expiryDate,
    credentialId: certificate.credentialId ?? '',
    verificationLink: certificate.verificationLink ?? '',
    description: certificate.description ?? '',
    tags: certificate.tags,
    attachment: switch (certificate.file) {
      final file? => StoredAttachment(file),
      null => const NoAttachment(),
    },
  );

  static const maxTitleLength = 80;
  static const maxTags = 8;

  final String title;
  final String issuer;
  final DateTime? issueDate;
  final DateTime? expiryDate;
  final String credentialId;
  final String verificationLink;
  final String description;
  final List<String> tags;
  final DraftAttachment attachment;

  static String limitTitle(String title) => title.runes.length <= maxTitleLength
      ? title
      : String.fromCharCodes(title.runes.take(maxTitleLength));

  /// The values as they would be stored: surrounding spaces removed.
  CertificateDraft get trimmed => CertificateDraft(
    title: limitTitle(title.trim()),
    issuer: issuer.trim(),
    issueDate: issueDate,
    expiryDate: expiryDate,
    credentialId: credentialId.trim(),
    verificationLink: verificationLink.trim(),
    description: description.trim(),
    tags: tags,
    attachment: attachment,
  );

  /// Adds a tag unless it is empty, already there, or one too many.
  CertificateDraft withTag(String raw) {
    var tag = raw.trim();
    if (tag.startsWith('#')) tag = tag.substring(1).trim();
    if (tag.isEmpty || tags.contains(tag) || tags.length >= maxTags) {
      return this;
    }
    return copyWith(tags: [...tags, tag]);
  }

  CertificateDraft withoutTag(String tag) =>
      copyWith(tags: tags.where((other) => other != tag).toList());

  CertificateDraft withIssueDate(DateTime? date) =>
      _withDates(date, expiryDate);

  CertificateDraft withExpiryDate(DateTime? date) =>
      _withDates(issueDate, date);

  CertificateDraft copyWith({
    String? title,
    String? issuer,
    String? credentialId,
    String? verificationLink,
    String? description,
    List<String>? tags,
    DraftAttachment? attachment,
  }) => CertificateDraft(
    title: title ?? this.title,
    issuer: issuer ?? this.issuer,
    issueDate: issueDate,
    expiryDate: expiryDate,
    credentialId: credentialId ?? this.credentialId,
    verificationLink: verificationLink ?? this.verificationLink,
    description: description ?? this.description,
    tags: tags ?? this.tags,
    attachment: attachment ?? this.attachment,
  );

  CertificateDraft _withDates(DateTime? issued, DateTime? expires) =>
      CertificateDraft(
        title: title,
        issuer: issuer,
        issueDate: issued,
        expiryDate: expires,
        credentialId: credentialId,
        verificationLink: verificationLink,
        description: description,
        tags: tags,
        attachment: attachment,
      );

  @override
  bool operator ==(Object other) =>
      other is CertificateDraft &&
      other.title == title &&
      other.issuer == issuer &&
      other.issueDate == issueDate &&
      other.expiryDate == expiryDate &&
      other.credentialId == credentialId &&
      other.verificationLink == verificationLink &&
      other.description == description &&
      other.tags.length == tags.length &&
      other.tags.indexed.every((entry) => tags[entry.$1] == entry.$2) &&
      other.attachment == attachment;

  @override
  int get hashCode => Object.hash(
    title,
    issuer,
    issueDate,
    expiryDate,
    credentialId,
    verificationLink,
    description,
    Object.hashAll(tags),
    attachment,
  );
}
