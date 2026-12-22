import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/entry_ref.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/entry_type.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/indexed_entry.dart';
import 'package:my_hub/shared/entry_catalog/domain/usecases/all_tags.dart';
import 'package:my_hub/shared/entry_catalog/domain/usecases/resolve_tag.dart';
import 'package:my_hub/shared/entry_catalog/domain/usecases/suggest_tags.dart';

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
  group('AllTags', () {
    const allTags = AllTags();

    test('collects the tags of every entry once', () {
      final tags = allTags([
        entry(1, ['work', 'books']),
        entry(2, ['books']),
      ]);

      expect(tags, unorderedEquals(['work', 'books']));
    });

    test(
      'tags that differ only in case are one tag with the most used spelling',
      () {
        final tags = allTags([
          entry(1, ['Work']),
          entry(2, ['work']),
          entry(3, ['work']),
        ]);

        expect(tags, ['work']);
      },
    );

    test('a tie keeps the alphabetically first spelling', () {
      expect(
        allTags([
          entry(1, ['Work']),
          entry(2, ['work']),
        ]),
        ['Work'],
      );
    });

    test('most used tags come first, then alphabetical', () {
      final tags = allTags([
        entry(1, ['b', 'a']),
        entry(2, ['b']),
        entry(3, ['c']),
      ]);

      expect(tags, ['b', 'a', 'c']);
    });

    test('no entries means no tags', () {
      expect(allTags(const []), isEmpty);
    });
  });

  group('SuggestTags', () {
    const suggest = SuggestTags();
    const all = [
      'work',
      'workshop',
      'network',
      'books',
      'reading',
      'rework',
      'worker',
    ];

    test('nothing typed suggests nothing', () {
      expect(suggest(all, '', const []), isEmpty);
      expect(suggest(all, '   ', const []), isEmpty);
    });

    test('suggests tags containing the typed text ignoring case', () {
      expect(
        suggest(all, 'WORK', const []).toSet(),
        {'work', 'workshop', 'network', 'rework', 'worker'}.take(5).toSet(),
      );
    });

    test('tags starting with the text come before the others', () {
      final result = suggest(['rework', 'work', 'network'], 'work', const []);

      expect(result, ['work', 'rework', 'network']);
    });

    test('is limited to 5', () {
      expect(suggest(all, 'o', const []), hasLength(5));
    });

    test('leaves out tags already on the entry, ignoring case', () {
      expect(suggest(['work', 'books'], 'o', ['WORK']), ['books']);
    });

    test('matches Arabic ignoring tashkeel and alef forms', () {
      expect(suggest(['إنجاز', 'كتب'], 'انج', const []), ['إنجاز']);
    });

    test('nothing matching suggests nothing', () {
      expect(suggest(all, 'zzz', const []), isEmpty);
    });
  });

  group('ResolveTag', () {
    const resolve = ResolveTag();

    test('uses the existing spelling when the text matches ignoring case', () {
      expect(resolve(['Work', 'books'], 'work'), 'Work');
      expect(resolve(['Work', 'books'], '  BOOKS '), 'books');
    });

    test('a new tag keeps what was typed, trimmed', () {
      expect(resolve(['work'], '  Garden '), 'Garden');
    });

    test('does not unify Arabic spellings', () {
      expect(resolve(['إنجاز'], 'انجاز'), 'انجاز');
    });
  });
}
