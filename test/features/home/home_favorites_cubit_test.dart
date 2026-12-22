import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/features/home/presentation/bloc/home_favorites_cubit.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/entry_ref.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/entry_type.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/indexed_entry.dart';
import 'package:my_hub/shared/entry_catalog/domain/usecases/watch_entry_index.dart';
import 'package:my_hub/shared/entry_catalog/domain/usecases/watch_favorites.dart';

import '../../support/fake_entry_catalog.dart';

IndexedEntry entry(int id, {bool favorite = true}) => IndexedEntry(
  ref: EntryRef(EntryType.note, id),
  title: 'Entry $id',
  preview: '',
  tags: const [],
  isFavorite: favorite,
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026, 1, id),
);

void main() {
  late FakeEntryCatalog catalog;
  late HomeFavoritesCubit cubit;

  setUp(() {
    catalog = FakeEntryCatalog();
    cubit = HomeFavoritesCubit(WatchFavorites(WatchEntryIndex(catalog)));
    addTearDown(cubit.close);
  });

  test('starts before reading', () {
    expect(cubit.state, isA<HomeFavoritesInitialState>());
  });

  test('loading, then the favorites', () async {
    catalog.entries.addAll([entry(1), entry(2), entry(3, favorite: false)]);
    final states = <HomeFavoritesState>[];
    cubit.stream.listen(states.add);

    cubit.load();
    await pumpEventQueue();

    expect(states.first, isA<HomeFavoritesLoadingState>());
    final loaded = states.last as HomeFavoritesLoadedState;
    expect(loaded.entries.map((entry) => entry.ref.id), [2, 1]);
  });

  test('no favorite is the empty state', () async {
    catalog.entries.add(entry(1, favorite: false));

    cubit.load();
    await pumpEventQueue();

    expect(cubit.state, isA<HomeFavoritesEmptyState>());
  });

  test('a star elsewhere updates the section', () async {
    cubit.load();
    await pumpEventQueue();
    catalog.entries.add(entry(1));
    catalog.notifyChanged();
    await pumpEventQueue();

    expect(cubit.state, isA<HomeFavoritesLoadedState>());
  });

  test('an unreadable index is an error and load retries', () async {
    catalog.isUnreadable = true;
    cubit.load();
    await pumpEventQueue();
    final error = cubit.state as HomeFavoritesErrorState;
    expect(error.message, 'storageUnreadable');
    expect(error.isRetryable, isTrue);

    catalog.isUnreadable = false;
    cubit.load();
    await pumpEventQueue();

    expect(cubit.state, isA<HomeFavoritesEmptyState>());
  });
}
