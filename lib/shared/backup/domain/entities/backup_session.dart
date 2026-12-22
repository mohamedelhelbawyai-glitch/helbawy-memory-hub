import '../../../entry_catalog/domain/entities/entry_type.dart';

/// An opened backup, ready to be restored. Nothing on the device has changed
/// yet; it must be discarded when the owner is done with it.
abstract interface class BackupSession {
  /// How many entries of each type the backup holds.
  Map<EntryType, int> get entryCounts;

  int get attachmentCount;
}
