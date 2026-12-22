import '../../domain/entities/certificate.dart';
import '../../domain/entities/certificate_draft.dart';
import '../../domain/entities/certificate_file.dart';

/// Translates between database rows and certificates.
abstract final class CertificateRowModel {
  static Map<String, Object?> newRowOf(CertificateDraft draft, int now) => {
    ...rowOf(draft, now),
    'created_at': now,
  };

  /// The values of an edit, which keeps the time of creation.
  static Map<String, Object?> rowOf(CertificateDraft draft, int now) => {
    'title': draft.title,
    'issuer': draft.issuer,
    'issue_date': _encodeDate(draft.issueDate!),
    'expiry_date': switch (draft.expiryDate) {
      final date? => _encodeDate(date),
      null => null,
    },
    'credential_id': _optional(draft.credentialId),
    'verification_link': _optional(draft.verificationLink),
    'description': _optional(draft.description),
    'updated_at': now,
  };

  static Map<String, Object?> fileRowOf(
    int certificateId,
    CertificateFile file,
  ) => {
    'certificate_id': certificateId,
    'relative_path': file.relativePath,
    'name': file.name,
    'kind': file.kind.name,
    'size_bytes': file.sizeBytes,
  };

  static CertificateFile fileOf(Map<String, Object?> row) => CertificateFile(
    relativePath: row['relative_path']! as String,
    name: row['name']! as String,
    kind: CertificateFileKind.values.byName(row['kind']! as String),
    sizeBytes: row['size_bytes']! as int,
  );

  static Certificate certificateOf(
    Map<String, Object?> row, {
    required List<String> tags,
    required CertificateFile? file,
  }) => Certificate(
    id: row['id']! as int,
    title: row['title']! as String,
    issuer: row['issuer']! as String,
    issueDate: _decodeDate(row['issue_date']! as String),
    expiryDate: switch (row['expiry_date']) {
      final String date => _decodeDate(date),
      _ => null,
    },
    credentialId: row['credential_id'] as String?,
    verificationLink: row['verification_link'] as String?,
    description: row['description'] as String?,
    tags: tags,
    file: file,
    isFavorite: (row['is_favorite'] as int?) == 1,
    createdAt: _decodeTime(row['created_at']! as int),
    updatedAt: _decodeTime(row['updated_at']! as int),
  );

  static String? _optional(String value) => value.isEmpty ? null : value;

  /// `YYYY-MM-DD`, which also sorts by date.
  static String _encodeDate(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  static DateTime _decodeDate(String date) => DateTime.parse(date);

  static DateTime _decodeTime(int epochMilliseconds) =>
      DateTime.fromMillisecondsSinceEpoch(epochMilliseconds);
}
