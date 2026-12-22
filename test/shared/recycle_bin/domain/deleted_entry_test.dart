import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/entry_ref.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/entry_type.dart';
import 'package:my_hub/shared/recycle_bin/domain/entities/deleted_entry.dart';

DeletedEntry deletedAt(DateTime moment) => DeletedEntry(
  ref: const EntryRef(EntryType.note, 1),
  title: 'Idea',
  deletedAt: moment,
);

void main() {
  final deleted = DateTime(2026, 12, 1, 15, 30);

  test('on the day of deletion 30 days are left', () {
    expect(deletedAt(deleted).daysLeftAt(DateTime(2026, 12, 1, 23)), 30);
  });

  test('counts whole local calendar days, not 24 hour spans', () {
    expect(deletedAt(deleted).daysLeftAt(DateTime(2026, 12, 2, 8)), 29);
  });

  test('the last listed day shows 1 day left', () {
    expect(deletedAt(deleted).daysLeftAt(DateTime(2026, 12, 30)), 1);
  });

  test('never shows less than 1 while the entry is listed', () {
    expect(deletedAt(deleted).daysLeftAt(DateTime(2026, 12, 31)), 1);
    expect(deletedAt(deleted).daysLeftAt(DateTime(2027, 3, 1)), 1);
  });

  test('a clock moved back counts as nothing elapsed', () {
    expect(deletedAt(deleted).daysLeftAt(DateTime(2026, 11, 1)), 30);
  });

  test('retention is 30 days', () {
    expect(DeletedEntry.retention, const Duration(days: 30));
  });
}
