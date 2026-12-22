import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/shared/list_query/domain/entities/list_filters.dart';
import 'package:my_hub/shared/list_query/domain/entities/list_ordering.dart';
import 'package:my_hub/shared/list_query/domain/entities/list_sort.dart';

void main() {
  group('ListSort', () {
    test('is kept as field:direction and read back', () {
      for (final field in SortField.values) {
        for (final direction in SortDirection.values) {
          final sort = ListSort(field, direction);
          expect(ListSort.parse(sort.stored), sort);
        }
      }
      expect(
        const ListSort(SortField.title, SortDirection.ascending).stored,
        'title:ascending',
      );
    });

    test('anything else is not a sort', () {
      for (final text in [
        null,
        '',
        'title',
        'title:up',
        'size:ascending',
        'a:b:c',
      ]) {
        expect(ListSort.parse(text), isNull, reason: '$text');
      }
    });

    test('the default order is recently updated', () {
      expect(ListSort.recentlyUpdated.field, SortField.updated);
      expect(ListSort.recentlyUpdated.isAscending, isFalse);
    });

    test('withDirection keeps the field', () {
      final sort = ListSort.recentlyUpdated.withDirection(
        SortDirection.ascending,
      );

      expect(sort.field, SortField.updated);
      expect(sort.isAscending, isTrue);
    });
  });

  group('ListFilters', () {
    test('has nothing active by default', () {
      expect(const ListFilters().activeCount, 0);
      expect(const ListFilters().isEmpty, isTrue);
    });

    test('counts favorites, each tag, each own option and the sort', () {
      const filters = ListFilters(
        favoritesOnly: true,
        tags: {'a', 'b'},
        own: {'x'},
        sort: ListSort.recentlyUpdated,
      );

      expect(filters.activeCount, 5);
    });

    test('sets are equal by content, whatever their order', () {
      expect(
        const ListFilters(tags: {'a', 'b'}),
        const ListFilters(tags: {'b', 'a'}),
      );
      expect(
        const ListFilters(tags: {'a'}),
        isNot(const ListFilters(tags: {'b'})),
      );
    });

    test('copyWith keeps the sort and withSort keeps the rest', () {
      const filters = ListFilters(
        favoritesOnly: true,
        sort: ListSort.recentlyUpdated,
      );

      expect(filters.copyWith(tags: {'a'}).sort, ListSort.recentlyUpdated);
      expect(filters.withSort(null).favoritesOnly, isTrue);
      expect(filters.withSort(null).sort, isNull);
    });
  });

  group('ListOrdering', () {
    test('titles ignore case and follow the direction', () {
      expect(
        ListOrdering.byTitle('apple', 'Banana', SortDirection.ascending),
        lessThan(0),
      );
      expect(
        ListOrdering.byTitle('apple', 'Banana', SortDirection.descending),
        greaterThan(0),
      );
      expect(
        ListOrdering.byTitle('Apple', 'apple', SortDirection.ascending),
        0,
      );
    });

    test('a missing date goes last in both directions', () {
      final date = DateTime(2026);
      for (final direction in SortDirection.values) {
        expect(
          ListOrdering.byOptionalDate(null, date, direction),
          greaterThan(0),
        );
        expect(ListOrdering.byOptionalDate(date, null, direction), lessThan(0));
        expect(ListOrdering.byOptionalDate(null, null, direction), 0);
      }
    });

    test('dates follow the direction', () {
      final early = DateTime(2026);
      final late = DateTime(2027);

      expect(
        ListOrdering.byOptionalDate(early, late, SortDirection.ascending),
        lessThan(0),
      );
      expect(
        ListOrdering.byOptionalDate(early, late, SortDirection.descending),
        greaterThan(0),
      );
      expect(
        ListOrdering.byTime(early, late, SortDirection.descending),
        greaterThan(0),
      );
    });
  });
}
