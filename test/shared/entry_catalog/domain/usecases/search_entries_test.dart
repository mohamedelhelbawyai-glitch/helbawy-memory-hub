import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/entry_ref.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/entry_type.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/indexed_entry.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/match_range.dart';
import 'package:my_hub/shared/entry_catalog/domain/usecases/search_entries.dart';

IndexedEntry entry(
  EntryType type,
  int id,
  String title, {
  String preview = '',
  List<String> tags = const [],
  int updated = 0,
}) => IndexedEntry(
  ref: EntryRef(type, id),
  title: title,
  preview: preview,
  tags: tags,
  isFavorite: false,
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026).add(Duration(days: updated)),
);

void main() {
  const search = SearchEntries();

  final index = [
    entry(EntryType.goal, 1, 'Read 24 books', tags: ['reading']),
    entry(EntryType.note, 2, 'Reading list', preview: 'Books to read next'),
    entry(EntryType.certificate, 3, 'Cloud practitioner', preview: 'Academy'),
    entry(EntryType.note, 4, 'Weekend ideas', updated: 5),
  ];

  test('fewer than 2 trimmed characters finds nothing', () {
    expect(search(index, ''), isEmpty);
    expect(search(index, 'r'), isEmpty);
    expect(search(index, '  r  '), isEmpty);
  });

  test('groups follow the entry type order and carry counts', () {
    final groups = search(index, 'read');

    expect(groups.map((group) => group.type), [EntryType.note, EntryType.goal]);
    expect(groups.map((group) => group.count), [1, 1]);
  });

  test('empty groups are left out', () {
    expect(search(index, 'academy').map((group) => group.type), [
      EntryType.certificate,
    ]);
  });

  test('every word must match somewhere, in any order', () {
    expect(search(index, 'books read'), hasLength(2));
    expect(search(index, 'books zebra'), isEmpty);
    expect(
      search(
        index,
        'reading books',
      ).expand((group) => group.hits).map((hit) => hit.entry.ref.id),
      unorderedEquals([1, 2]),
    );
  });

  test('matches tags too', () {
    expect(
      search(index, 'reading').expand((group) => group.hits),
      hasLength(2),
    );
  });

  test('ignores case', () {
    expect(search(index, 'CLOUD').single.type, EntryType.certificate);
  });

  test('marks matches in the title', () {
    final hit = search(index, 'read').first.hits.single;

    expect(hit.entry.title, 'Reading list');
    expect(hit.titleMatches, [const MatchRange(0, 4)]);
  });

  test('marks matches in the preview line', () {
    final hit = search(index, 'books').first.hits.single;

    expect(hit.previewText, 'Books to read next');
    expect(hit.previewMatches, [const MatchRange(0, 5)]);
  });

  test('a long preview is cut around the first match', () {
    final long = '${'a ' * 60}target ${'b ' * 60}';
    final hit = search([
      entry(EntryType.note, 9, 'Long', preview: long),
    ], 'target').single.hits.single;

    expect(hit.previewText.length, lessThan(100));
    expect(hit.previewText, contains('target'));
    final range = hit.previewMatches.single;
    expect(hit.previewText.substring(range.start, range.end), 'target');
  });

  test('line breaks in the preview become spaces', () {
    final hit = search([
      entry(EntryType.note, 9, 'Lines', preview: 'one\ntwo\n\nthree'),
    ], 'three').single.hits.single;

    expect(hit.previewText, 'one two three');
  });

  test('Arabic matches with and without tashkeel and alef forms', () {
    final arabic = [
      entry(EntryType.note, 1, 'أَحْمَد'),
      entry(EntryType.goal, 2, 'إبراهيم'),
    ];

    expect(search(arabic, 'احمد').single.type, EntryType.note);
    expect(search(arabic, 'أحمد').single.type, EntryType.note);
    expect(search(arabic, 'ابراهيم').single.type, EntryType.goal);
    expect(search(arabic, 'آبراهيم').single.type, EntryType.goal);
  });

  test('Arabic highlights cover the original letters including marks', () {
    final hit = search([
      entry(EntryType.note, 1, 'أَحْمَد'),
    ], 'احمد').single.hits.single;

    expect(hit.titleMatches, [const MatchRange(0, 7)]);
  });

  test('hits in a group are newest updated first', () {
    final hits = search([
      entry(EntryType.note, 1, 'Plan one', updated: 1),
      entry(EntryType.note, 2, 'Plan two', updated: 3),
    ], 'plan').single.hits;

    expect(hits.map((hit) => hit.entry.ref.id), [2, 1]);
  });

  test('2,000 entries are searched well under a second', () {
    final many = [
      for (var id = 0; id < 2000; id++)
        entry(
          EntryType.values[id % 3],
          id,
          'Entry number $id',
          preview: 'Some longer text about topic ${id % 50} ' * 8,
          tags: ['tag${id % 20}'],
        ),
    ];
    search(many, 'warm up');
    final clock = Stopwatch()..start();

    final groups = search(many, 'topic 7 entry');

    clock.stop();
    expect(groups, isNotEmpty);
    expect(clock.elapsedMilliseconds, lessThan(1000));
  });
}
