import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/entry_group.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/entry_ref.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/entry_type.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/indexed_entry.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/search_hit.dart';

IndexedEntry _entry(int id) => IndexedEntry(
  ref: EntryRef(EntryType.note, id),
  title: 'Note $id',
  preview: '',
  tags: const [],
  isFavorite: false,
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
);

void main() {
  test('count is the number of hits', () {
    final group = EntryGroup(
      type: EntryType.note,
      hits: [
        for (final id in [1, 2, 3])
          SearchHit(
            entry: _entry(id),
            titleMatches: const [],
            previewText: '',
            previewMatches: const [],
          ),
      ],
    );

    expect(group.count, 3);
  });

  test('refs are equal by type and id', () {
    expect(
      const EntryRef(EntryType.goal, 4),
      const EntryRef(EntryType.goal, 4),
    );
    expect(
      const EntryRef(EntryType.goal, 4),
      isNot(const EntryRef(EntryType.note, 4)),
    );
  });

  test('indexed entries are equal when their data is equal', () {
    expect(_entry(1), _entry(1));
    expect(_entry(1), isNot(_entry(2)));
  });
}
