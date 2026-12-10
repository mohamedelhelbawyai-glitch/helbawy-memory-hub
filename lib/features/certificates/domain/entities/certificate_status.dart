import '../../../../core/calendar_date.dart' as calendar;

/// Worked out from the expiry date; never entered or stored.
enum CertificateStatus {
  active,
  expiringSoon,
  expired;

  static const soonDays = 30;

  static CertificateStatus of(DateTime? expiryDate, {required DateTime today}) {
    if (expiryDate == null) return active;
    final days = daysBetween(today, expiryDate);
    if (days < 0) return expired;
    return days <= soonDays ? expiringSoon : active;
  }

  /// Whole calendar days from [from] to [to], unmoved by daylight saving.
  static int daysBetween(DateTime from, DateTime to) =>
      calendar.daysBetween(from, to);
}
