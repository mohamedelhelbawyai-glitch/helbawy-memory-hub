/// How a restore treats what is already on the device.
sealed class RestoreMode {
  const RestoreMode();
}

/// Erases everything on the device, then uses the backup.
final class ReplaceAll extends RestoreMode {
  const ReplaceAll();
}

/// Keeps everything on the device and adds the entries of the backup; an entry
/// that is already there is not added again (D20).
final class MergeEntries extends RestoreMode {
  const MergeEntries();
}
