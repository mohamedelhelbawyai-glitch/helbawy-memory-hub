import '../repositories/backup_file_picker.dart';

final class PickBackupFile {
  const PickBackupFile(this._picker);

  final BackupFilePicker _picker;

  Future<String?> call() => _picker.pick();
}
