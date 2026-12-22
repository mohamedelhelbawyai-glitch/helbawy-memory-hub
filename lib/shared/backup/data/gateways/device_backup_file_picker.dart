import 'package:file_picker/file_picker.dart';

import '../../domain/repositories/backup_file_picker.dart';

/// The system's file picker. It accepts any file: the app checks what it got,
/// because iOS cannot be told what a backup's extension is without a platform
/// change (research R-6).
final class DeviceBackupFilePicker implements BackupFilePicker {
  const DeviceBackupFilePicker();

  @override
  Future<String?> pick() async => (await FilePicker.pickFile())?.path;
}
