import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/entry_ref.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/entry_type.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/indexed_entry.dart';
import 'package:my_hub/shared/entry_catalog/domain/usecases/find_entries_by_tag.dart';

IndexedEntry entry(
  EntryType type,
  int id,
  List<String> tags, {
  int updated = 0,
  String preview = '',
}) => IndexedEntry(
  ref: EntryRef(type, id),
  title: 'Entry $id',
  preview: preview,
  tags: tags,
  isFavorite: false,
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026).add(Duration(days: updated)),
);

void main() {
  const find = FindEntriesByTag();

  final index = [
    entry(EntryType.goal, 1, ['work']),
    entry(EntryType.note, 2, ['Work', 'books'], preview: 'Plan\nthe week'),
    entry(EntryType.note, 3, ['books']),
    entry(EntryType.certificate, 4, ['WORK'], updated: 3),
    entry(EntryType.note, 5, ['work'], updated: 9),
  ];

  test('finds entries of every type with the tag, ignoring case', () {
    final groups = find(index, 'work');

    expect(groups.map((group) => group.type), [
      EntryType.certificate,
      EntryType.note,
      EntryType.goal,
    ]);
    expect(groups.map((group) => group.count), [1, 2, 1]);
  });

  test('entries in a group are newest updated first', () {
    final notes = find(index, 'work')[1];

    expect(notes.hits.map((hit) => hit.entry.ref.id), [5, 2]);
  });

  test('a hit shows a one-line preview and no highlights', () {
    final hit = find(index, 'work')[1].hits.last;

    expect(hit.previewText, 'Plan the week');
    expect(hit.titleMatches, isEmpty);
    expect(hit.previewMatches, isEmpty);
  });

  test('a tag nobody uses finds nothing', () {
    expect(find(index, 'garden'), isEmpty);
  });

  test('matches the whole tag, not a part of it', () {
    expect(find(index, 'wor'), isEmpty);
  });
}
