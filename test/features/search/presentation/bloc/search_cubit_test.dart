import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/features/search/presentation/bloc/search_cubit.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/entry_ref.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/entry_type.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/indexed_entry.dart';
import 'package:my_hub/shared/entry_catalog/domain/usecases/search_entries.dart';
import 'package:my_hub/shared/entry_catalog/domain/usecases/watch_entry_index.dart';

import '../../../../support/fake_entry_catalog.dart';

IndexedEntry entry(int id, String title, {EntryType type = EntryType.note}) =>
    IndexedEntry(
      ref: EntryRef(type, id),
      title: title,
      preview: '',
      tags: const [],
      isFavorite: false,
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
    );

void main() {
  late FakeEntryCatalog catalog;
  late SearchCubit cubit;

  setUp(() {
    catalog = FakeEntryCatalog()
      ..entries.addAll([
        entry(1, 'Reading list'),
        entry(2, 'Read 24 books', type: EntryType.goal),
      ]);
    cubit = SearchCubit(
      watchIndex: WatchEntryIndex(catalog),
      searchEntries: const SearchEntries(),
    );
    addTearDown(cubit.close);
  });

  test('starts at the hint', () {
    expect(cubit.state, isA<SearchInitialState>());
  });

  test('stays at the hint for fewer than 2 characters', () async {
    await cubit.load();
    cubit.changed('r');

    expect(cubit.state, isA<SearchInitialState>());
  });

  test('2 characters give groups', () async {
    await cubit.load();
    cubit.changed('re');

    final state = cubit.state as SearchLoadedState;
    expect(state.query, 're');
    expect(state.groups.map((group) => group.type), [
      EntryType.note,
      EntryType.goal,
    ]);
  });

  test('nothing found gives the empty state with the query', () async {
    await cubit.load();
    cubit.changed('zzz');

    expect(cubit.state, const SearchEmptyState('zzz'));
  });

  test('typing before the first read shows loading, then the result', () async {
    final loading = cubit.load();
    cubit.changed('read');
    expect(cubit.state, isA<SearchLoadingState>());

    await loading;
    await pumpEventQueue();

    expect(cubit.state, isA<SearchLoadedState>());
  });

  test('clearing returns to the hint', () async {
    await cubit.load();
    cubit.changed('read');
    cubit.cleared();

    expect(cubit.state, isA<SearchInitialState>());
  });

  test('a change in stored entries runs the same query again', () async {
    await cubit.load();
    cubit.changed('read');
    catalog.entries.add(entry(3, 'Reading plan'));
    catalog.notifyChanged();
    await pumpEventQueue();

    final state = cubit.state as SearchLoadedState;
    expect(state.groups.expand((group) => group.hits), hasLength(3));
  });

  test('an unreadable index is an error, never "no matches"', () async {
    catalog.isUnreadable = true;
    await cubit.load();
    cubit.changed('read');

    final state = cubit.state as SearchErrorState;
    expect(state.message, 'storageUnreadable');
    expect(state.isRetryable, isTrue);
  });

  test('retry reads again and shows the result', () async {
    catalog.isUnreadable = true;
    await cubit.load();
    cubit.changed('read');
    catalog.isUnreadable = false;

    await cubit.retry();

    expect(cubit.state, isA<SearchLoadedState>());
  });

  test('with no entries at all, a query finds nothing', () async {
    catalog.entries.clear();
    await cubit.load();
    cubit.changed('read');

    expect(cubit.state, isA<SearchEmptyState>());
  });
}
