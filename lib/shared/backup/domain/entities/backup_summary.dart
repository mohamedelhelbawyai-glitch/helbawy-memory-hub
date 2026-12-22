import 'package:equatable/equatable.dart';

import '../../../entry_catalog/domain/entities/entry_type.dart';

/// What a restore did: entries restored and skipped per type, and attachments.
final class BackupSummary extends Equatable {
  const BackupSummary({
    required this.restored,
    required this.skipped,
    required this.attachments,
  });

  final Map<EntryType, int> restored;

  /// Entries of the backup that were already on the device (Merge only).
  final Map<EntryType, int> skipped;
  final int attachments;

  int get restoredTotal => restored.values.fold(0, (a, b) => a + b);
  int get skippedTotal => skipped.values.fold(0, (a, b) => a + b);

  @override
  List<Object?> get props => [restored, skipped, attachments];
}
