abstract interface class BackupFilePicker {
  /// The path of a copy of the file the owner chose; null when nothing was
  /// chosen.
  Future<String?> pick();
}
