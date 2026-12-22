import 'certificate_file.dart';

/// A stored certificate. Dates are calendar dates without a time zone.
final class Certificate {
  const Certificate({
    required this.id,
    required this.title,
    required this.issuer,
    required this.issueDate,
    required this.createdAt,
    required this.updatedAt,
    this.expiryDate,
    this.credentialId,
    this.verificationLink,
    this.description,
    this.tags = const [],
    this.file,
    this.isFavorite = false,
  });

  final int id;
  final String title;
  final String issuer;
  final DateTime issueDate;
  final DateTime? expiryDate;
  final String? credentialId;
  final String? verificationLink;
  final String? description;
  final List<String> tags;
  final CertificateFile? file;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isFavorite;

  Certificate copyWith({bool? isFavorite}) => Certificate(
    id: id,
    title: title,
    issuer: issuer,
    issueDate: issueDate,
    createdAt: createdAt,
    updatedAt: updatedAt,
    expiryDate: expiryDate,
    credentialId: credentialId,
    verificationLink: verificationLink,
    description: description,
    tags: tags,
    file: file,
    isFavorite: isFavorite ?? this.isFavorite,
  );
}
