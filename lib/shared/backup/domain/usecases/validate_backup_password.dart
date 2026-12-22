import '../entities/backup_password_problem.dart';

/// The rules for a new backup password (D18).
final class ValidateBackupPassword {
  const ValidateBackupPassword();

  static const minLength = 8;

  /// The first problem, or null when the password can be used.
  BackupPasswordProblem? call(String password, String confirmation) {
    if (password.length < minLength) return BackupPasswordProblem.tooShort;
    if (password != confirmation) return BackupPasswordProblem.mismatch;
    return null;
  }
}
