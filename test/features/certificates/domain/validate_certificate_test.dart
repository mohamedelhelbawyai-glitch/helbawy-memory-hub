import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/features/certificates/domain/entities/certificate_draft.dart';
import 'package:my_hub/features/certificates/domain/usecases/validate_certificate.dart';

void main() {
  const validate = ValidateCertificate();
  final valid = CertificateDraft(
    title: 'Cloud',
    issuer: 'Academy',
    issueDate: DateTime(2025, 3, 14),
  );

  test('title, issuer and issue date are enough', () {
    expect(validate(valid), isEmpty);
  });

  test('each missing required field is named', () {
    expect(validate(const CertificateDraft()), {
      CertificateError.titleMissing,
      CertificateError.issuerMissing,
      CertificateError.issueDateMissing,
    });
  });

  test('spaces only count as empty', () {
    expect(validate(valid.copyWith(title: '   ', issuer: ' ')), {
      CertificateError.titleMissing,
      CertificateError.issuerMissing,
    });
  });

  test('stored values are trimmed and the title stops at 80', () {
    final trimmed = valid
        .copyWith(title: '  ${'ش' * 90} ', description: '   ')
        .trimmed;

    expect(trimmed.title, 'ش' * 80);
    expect(trimmed.description, isEmpty);
    expect(CertificateDraft.limitTitle('a' * 80), hasLength(80));
  });

  test('an expiry equal to the issue date is accepted, earlier is not', () {
    expect(validate(valid.withExpiryDate(DateTime(2025, 3, 14))), isEmpty);
    expect(validate(valid.withExpiryDate(DateTime(2025, 3, 13))), {
      CertificateError.expiryBeforeIssue,
    });
  });

  for (final link in [
    '',
    'http://example.com',
    'https://verify.example.org/c/1?x=2',
    '  https://example.com  ',
  ]) {
    test('accepts the link "$link"', () {
      expect(validate(valid.copyWith(verificationLink: link)), isEmpty);
    });
  }

  for (final link in [
    'example.com',
    'ftp://example.com',
    'https://localhost',
    'https://exa mple.com',
    'https://',
    'https:example.com',
  ]) {
    test('refuses the link "$link"', () {
      expect(validate(valid.copyWith(verificationLink: link)), {
        CertificateError.linkInvalid,
      });
    });
  }

  test('a tag loses one leading hash and surrounding spaces', () {
    expect(valid.withTag(' #cloud ').tags, ['cloud']);
    expect(valid.withTag('##x').tags, ['#x']);
  });

  test('empty, repeated and ninth tags are not added', () {
    var draft = valid;
    for (var index = 1; index <= 8; index++) {
      draft = draft.withTag('t$index');
    }

    expect(draft.withTag('t9').tags, hasLength(8));
    expect(valid.withTag('  ').tags, isEmpty);
    expect(valid.withTag('#').tags, isEmpty);
    expect(valid.withTag('a').withTag('#a').tags, ['a']);
    expect(draft.withoutTag('t1').tags, hasLength(7));
  });

  test('drafts with the same values are equal', () {
    expect(valid.withTag('a'), valid.withTag('a'));
    expect(valid.withTag('a'), isNot(valid.withTag('b')));
    expect(valid.withExpiryDate(DateTime(2030)), isNot(valid));
  });
}
