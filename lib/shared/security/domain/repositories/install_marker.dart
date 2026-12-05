/// A mark that exists only on the installation that made it: backups never
/// carry it. Both methods throw when the device cannot answer.
abstract interface class InstallMarker {
  Future<bool> exists();

  Future<void> create();
}
