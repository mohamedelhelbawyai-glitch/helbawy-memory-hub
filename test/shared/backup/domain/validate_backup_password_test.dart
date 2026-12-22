import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/shared/backup/domain/entities/backup_password_problem.dart';
import 'package:my_hub/shared/backup/domain/entities/backup_summary.dart';
import 'package:my_hub/shared/backup/domain/usecases/validate_backup_password.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/entry_type.dart';

void main() {
  const validate = ValidateBackupPassword();

  test('fewer than 8 characters is too short', () {
    expect(validate('1234567', '1234567'), BackupPasswordProblem.tooShort);
    expect(validate('', ''), BackupPasswordProblem.tooShort);
  });

  test('exactly 8 characters is enough', () {
    expect(validate('12345678', '12345678'), isNull);
  });

  test('a different confirmation is a mismatch', () {
    expect(validate('12345678', '12345679'), BackupPasswordProblem.mismatch);
    expect(validate('12345678', ''), BackupPasswordProblem.mismatch);
  });

  test('too short is reported before a mismatch', () {
    expect(validate('abc', 'abd'), BackupPasswordProblem.tooShort);
  });

  test('length counts characters, so Arabic and spaces work', () {
    expect(validate('كلمة سر 12', 'كلمة سر 12'), isNull);
  });

  test('a summary adds up restored and skipped entries', () {
    const summary = BackupSummary(
      restored: {EntryType.note: 2, EntryType.goal: 1},
      skipped: {EntryType.note: 1},
      attachments: 3,
    );

    expect(summary.restoredTotal, 3);
    expect(summary.skippedTotal, 1);
  });
}
