import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/features/notes/domain/entities/note_list_query.dart';
import 'package:my_hub/features/notes/domain/entities/note_type.dart';
import 'package:my_hub/shared/list_query/domain/entities/list_filters.dart';
import 'package:my_hub/shared/list_query/domain/entities/list_sort.dart';

import '../../../support/note_fakes.dart';

void main() {
  final notes = [
    aNote(
      id: 1,
      title: 'Weekend ideas',
      body: 'Go hiking',
      type: NoteType.idea,
      tags: const ['plans'],
      createdAt: DateTime(2026, 1, 3),
      updatedAt: DateTime(2026, 3, 1),
      isFavorite: true,
    ),
    aNote(
      id: 2,
      title: 'Budget',
      body: 'Review the BUDGET numbers',
      type: NoteType.work,
      tags: const ['money', 'plans'],
      createdAt: DateTime(2026, 1, 1),
      updatedAt: DateTime(2026, 3, 3),
    ),
    aNote(
      id: 3,
      title: 'alpha',
      body: '',
      type: NoteType.personal,
      createdAt: DateTime(2026, 1, 2),
      updatedAt: DateTime(2026, 3, 2),
    ),
  ];

  NoteListQuery query({
    String search = '',
    bool favoritesOnly = false,
    Set<String> tags = const {},
    Set<String> types = const {},
    ListSort? sort,
  }) => NoteListQuery(
    search: search,
    filters: ListFilters(
      favoritesOnly: favoritesOnly,
      tags: tags,
      own: types,
      sort: sort,
    ),
  );

  List<int> ids(NoteListQuery query) => [
    for (final note in query.select(notes)) note.id,
  ];

  test('with nothing chosen it keeps the stored order', () {
    expect(ids(query()), [1, 2, 3]);
  });

  test('search finds title, body and tags ignoring case', () {
    expect(ids(query(search: 'budget')), [2]);
    expect(ids(query(search: 'HIKING')), [1]);
    expect(ids(query(search: 'plans')), [1, 2]);
  });

  test('favorites, tags and types narrow the list', () {
    expect(ids(query(favoritesOnly: true)), [1]);
    expect(ids(query(tags: {'money'})), [2]);
    expect(ids(query(types: {'idea', 'personal'})), [1, 3]);
  });

  test('filters combine', () {
    expect(ids(query(tags: {'plans'}, types: {'work'})), [2]);
  });

  test('title sorts ignoring case in both directions', () {
    const title = ListSort(SortField.title, SortDirection.ascending);

    expect(ids(query(sort: title)), [3, 2, 1]);
    expect(ids(query(sort: title.withDirection(SortDirection.descending))), [
      1,
      2,
      3,
    ]);
  });

  test('created and updated sort in both directions', () {
    const created = ListSort(SortField.created, SortDirection.ascending);
    const updated = ListSort(SortField.updated, SortDirection.descending);

    expect(ids(query(sort: created)), [2, 3, 1]);
    expect(ids(query(sort: updated)), [2, 3, 1]);
    expect(ids(query(sort: updated.withDirection(SortDirection.ascending))), [
      1,
      3,
      2,
    ]);
  });

  test('tagsOf lists each tag once, alphabetically', () {
    expect(NoteListQuery.tagsOf(notes), ['money', 'plans']);
  });

  test('activeFilterCount counts favorites, tags, types and sort', () {
    expect(
      query(
        favoritesOnly: true,
        tags: {'a', 'b'},
        types: {'idea'},
        sort: ListSort.recentlyUpdated,
      ).activeFilterCount,
      5,
    );
  });

  test('withoutFilters keeps the search only', () {
    expect(
      query(search: 'x', types: {'idea'}).withoutFilters(),
      query(search: 'x'),
    );
  });
}
