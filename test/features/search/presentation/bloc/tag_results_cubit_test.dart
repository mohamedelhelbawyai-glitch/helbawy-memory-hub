import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/features/search/presentation/bloc/search_cubit.dart';
import 'package:my_hub/features/search/presentation/bloc/tag_results_cubit.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/entry_ref.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/entry_type.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/indexed_entry.dart';
import 'package:my_hub/shared/entry_catalog/domain/usecases/find_entries_by_tag.dart';
import 'package:my_hub/shared/entry_catalog/domain/usecases/watch_entry_index.dart';

import '../../../../support/fake_entry_catalog.dart';

IndexedEntry entry(int id, List<String> tags) => IndexedEntry(
  ref: EntryRef(EntryType.note, id),
  title: 'Entry $id',
  preview: '',
  tags: tags,
  isFavorite: false,
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
);

void main() {
  late FakeEntryCatalog catalog;
  late TagResultsCubit cubit;

  setUp(() {
    catalog = FakeEntryCatalog()
      ..entries.addAll([
        entry(1, ['work']),
        entry(2, ['books']),
      ]);
    cubit = TagResultsCubit(
      'Work',
      watchIndex: WatchEntryIndex(catalog),
      findByTag: const FindEntriesByTag(),
    );
    addTearDown(cubit.close);
  });

  test('starts loading', () {
    expect(cubit.state, isA<SearchLoadingState>());
  });

  test('shows the entries with the tag, ignoring case', () async {
    await cubit.load();

    final state = cubit.state as SearchLoadedState;
    expect(state.groups.single.hits.single.entry.ref.id, 1);
  });

  test('no entry with the tag is the empty state', () async {
    catalog.entries.clear();

    await cubit.load();

    expect(cubit.state, isA<SearchEmptyState>());
  });

  test('follows changes: a new tagged entry appears', () async {
    await cubit.load();
    catalog.entries.add(entry(3, ['WORK']));
    catalog.notifyChanged();
    await pumpEventQueue();

    final state = cubit.state as SearchLoadedState;
    expect(state.groups.single.count, 2);
  });

  test('removing the last tagged entry shows the empty state', () async {
    await cubit.load();
    catalog.entries.removeWhere((entry) => entry.tags.contains('work'));
    catalog.notifyChanged();
    await pumpEventQueue();

    expect(cubit.state, isA<SearchEmptyState>());
  });

  test('an unreadable index is an error and retry reads again', () async {
    catalog.isUnreadable = true;
    await cubit.load();
    expect(cubit.state, isA<SearchErrorState>());

    catalog.isUnreadable = false;
    await cubit.retry();

    expect(cubit.state, isA<SearchLoadedState>());
  });
}
