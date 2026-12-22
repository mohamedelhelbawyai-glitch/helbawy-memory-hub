import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/entry_ref.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/entry_type.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/indexed_entry.dart';
import 'package:my_hub/shared/entry_catalog/domain/usecases/all_tags.dart';
import 'package:my_hub/shared/entry_catalog/domain/usecases/watch_entry_index.dart';
import 'package:my_hub/shared/entry_catalog/presentation/bloc/all_tags_cubit.dart';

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
  late AllTagsCubit cubit;

  setUp(() {
    catalog = FakeEntryCatalog()..entries.add(entry(1, ['work']));
    cubit = AllTagsCubit(
      watchIndex: WatchEntryIndex(catalog),
      allTags: const AllTags(),
    );
    addTearDown(cubit.close);
  });

  test('starts with no tags', () {
    expect(cubit.state, isEmpty);
  });

  test('offers the tags in use after loading', () async {
    cubit.load();
    await pumpEventQueue();

    expect(cubit.state, ['work']);
  });

  test('follows changes in stored entries', () async {
    cubit.load();
    await pumpEventQueue();
    catalog.entries.add(entry(2, ['books']));
    catalog.notifyChanged();
    await pumpEventQueue();

    expect(cubit.state, unorderedEquals(['work', 'books']));
  });

  test('an unreadable index keeps the last tags and never fails', () async {
    cubit.load();
    await pumpEventQueue();
    catalog.isUnreadable = true;
    catalog.notifyChanged();
    await pumpEventQueue();

    expect(cubit.state, ['work']);
  });
}
