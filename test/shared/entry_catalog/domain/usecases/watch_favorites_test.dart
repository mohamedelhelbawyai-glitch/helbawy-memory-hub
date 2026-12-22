import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/entry_ref.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/entry_type.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/indexed_entry.dart';
import 'package:my_hub/shared/entry_catalog/domain/usecases/watch_entry_index.dart';
import 'package:my_hub/shared/entry_catalog/domain/usecases/watch_favorites.dart';

import '../../../../support/fake_entry_catalog.dart';

IndexedEntry entry(
  int id, {
  bool favorite = true,
  int updated = 0,
  EntryType type = EntryType.note,
}) => IndexedEntry(
  ref: EntryRef(type, id),
  title: 'Entry $id',
  preview: '',
  tags: const [],
  isFavorite: favorite,
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026).add(Duration(days: updated)),
);

void main() {
  late FakeEntryCatalog catalog;
  late WatchFavorites watch;

  setUp(() {
    catalog = FakeEntryCatalog();
    watch = WatchFavorites(WatchEntryIndex(catalog));
  });

  Future<List<IndexedEntry>> first() async => switch (await watch().first) {
    Success(:final value) => value,
    Failed() => fail('failed'),
  };

  test('keeps only favorites, newest updated first, across types', () async {
    catalog.entries.addAll([
      entry(1, updated: 1),
      entry(2, favorite: false, updated: 9),
      entry(3, updated: 5, type: EntryType.goal),
      entry(4, updated: 3, type: EntryType.certificate),
    ]);

    expect((await first()).map((entry) => entry.ref.id), [3, 4, 1]);
  });

  test('shows at most 4', () async {
    catalog.entries.addAll([
      for (var id = 1; id <= 7; id++) entry(id, updated: id),
    ]);

    expect((await first()).map((entry) => entry.ref.id), [7, 6, 5, 4]);
  });

  test('no favorites is an empty list', () async {
    catalog.entries.add(entry(1, favorite: false));

    expect(await first(), isEmpty);
  });

  test('passes a read failure on', () async {
    catalog.isUnreadable = true;

    expect(await watch().first, isA<Failed<List<IndexedEntry>>>());
  });

  test('emits again when entries change', () async {
    catalog.entries.add(entry(1));
    final emissions = <List<int>>[];
    final subscription = watch().listen((result) {
      if (result case Success(:final value)) {
        emissions.add([for (final entry in value) entry.ref.id]);
      }
    });
    await pumpEventQueue();

    catalog.entries.add(entry(2, updated: 2));
    catalog.notifyChanged();
    await pumpEventQueue();

    expect(emissions, [
      [1],
      [2, 1],
    ]);
    await subscription.cancel();
  });
}
