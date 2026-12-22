/// The file does not start like a backup of this app.
final class NotABackupException implements Exception {
  const NotABackupException();

  @override
  String toString() => 'Not a backup file of this app';
}

/// The backup was written by a newer version of the app.
final class NewerBackupException implements Exception {
  const NewerBackupException(this.version);

  final int version;

  @override
  String toString() => 'Backup format $version is newer than this app knows';
}

/// The password is wrong, or the file was changed or cut short. They cannot be
/// told apart: authenticated encryption fails the same way for both.
final class WrongPasswordOrDamagedException implements Exception {
  const WrongPasswordOrDamagedException();

  @override
  String toString() => 'Wrong password or damaged backup';
}
