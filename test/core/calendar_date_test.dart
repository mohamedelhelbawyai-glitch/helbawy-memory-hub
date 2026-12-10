import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/calendar_date.dart';

void main() {
  group('daysBetween', () {
    test('same day is 0', () {
      expect(
        daysBetween(DateTime(2026, 12, 5, 9), DateTime(2026, 12, 5, 23, 59)),
        0,
      );
    });

    test('tomorrow is 1', () {
      expect(
        daysBetween(DateTime(2026, 12, 5, 23, 59), DateTime(2026, 12, 6)),
        1,
      );
    });

    test('yesterday is -1', () {
      expect(daysBetween(DateTime(2026, 12, 5), DateTime(2026, 12, 4, 23)), -1);
    });

    test('across a daylight-saving change', () {
      for (var month = 1; month <= 12; month++) {
        expect(
          daysBetween(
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

    test('across year end', () {
      expect(
        daysBetween(DateTime(2026, 12, 31, 22), DateTime(2027, 1, 1, 1)),
        1,
      );
    });

    test('time of day is ignored', () {
      expect(
        daysBetween(DateTime(2026, 3, 1, 0, 1), DateTime(2026, 3, 3, 23, 59)),
        2,
      );
    });
  });

  group('dateOnly', () {
    test('drops the time of day', () {
      expect(dateOnly(DateTime(2026, 12, 5, 17, 42, 3)), DateTime(2026, 12, 5));
    });
  });
}
