import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final ar = lookupAppLocalizations(const Locale('ar'));

  test('the delete dialog promises 30 days in both languages', () {
    expect(en.deleteTitle, 'Move to Recently Deleted?');
    expect(
      en.deleteBody,
      'You can restore it from Settings, Recently Deleted, for 30 days. '
      'After that it is deleted for good.',
    );
    expect(en.deleteConfirm, 'Move to Recently Deleted');
    expect(en.deletedMessage, 'Moved to Recently Deleted');
    expect(ar.deleteBody, contains('30'));
    expect(ar.deleteBody, contains('المحذوفات الأخيرة'));
  });

  test('the forgot-PIN text says a backup can be restored afterwards', () {
    expect(en.forgotBody, endsWith('unless you restore a backup afterwards.'));
    expect(ar.forgotBody, contains('نسخة احتياطية'));
  });

  test('days left reads naturally in both languages', () {
    expect(en.deletedDaysLeft(1), '1 day left');
    expect(en.deletedDaysLeft(12), '12 days left');
    expect(ar.deletedDaysLeft(1), 'باقي يوم واحد');
    expect(ar.deletedDaysLeft(2), 'باقي يومان');
    expect(ar.deletedDaysLeft(12), 'باقي 12 يومًا');
  });
}
