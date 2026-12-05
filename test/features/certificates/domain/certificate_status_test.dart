import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/features/certificates/domain/entities/certificate_status.dart';

void main() {
  final today = DateTime(2026, 12, 5, 23, 59);

  CertificateStatus statusIn(int days) =>
      CertificateStatus.of(DateTime(2026, 12, 5 + days), today: today);

  test('the boundary days', () {
    expect(statusIn(-1), CertificateStatus.expired);
    expect(statusIn(0), CertificateStatus.expiringSoon);
    expect(statusIn(30), CertificateStatus.expiringSoon);
    expect(statusIn(31), CertificateStatus.active);
  });

  test('no expiry date is active', () {
    expect(CertificateStatus.of(null, today: today), CertificateStatus.active);
  });

  test('days are calendar days, across any clock change', () {
    for (var month = 1; month <= 12; month++) {
      expect(
        CertificateStatus.daysBetween(
          DateTime(2026, month, 1, 23),
          DateTime(2026, month + 1, 1),
        ),
        DateTime.utc(
          2026,
          month + 1,
        ).difference(DateTime.utc(2026, month)).inDays,
      );
    }
  });
}
