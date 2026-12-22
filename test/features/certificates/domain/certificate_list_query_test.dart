import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/features/certificates/domain/entities/certificate_list_query.dart';
import 'package:my_hub/features/certificates/domain/entities/certificate_status.dart';
import 'package:my_hub/shared/list_query/domain/entities/list_filters.dart';
import 'package:my_hub/shared/list_query/domain/entities/list_sort.dart';

import '../../../support/certificate_fakes.dart';

void main() {
  final today = DateTime(2026, 12, 10);

  final cloud = aCertificate(
    id: 1,
    title: 'Cloud practitioner',
    issuer: 'Example Academy',
    expiryDate: DateTime(2027, 6, 1),
    tags: const ['aws', 'cloud'],
    isFavorite: true,
  );
  final safety = aCertificate(
    id: 2,
    title: 'Safety basics',
    issuer: 'Safe Corp',
    expiryDate: DateTime(2026, 12, 20),
    tags: const ['health'],
  );
  final old = aCertificate(
    id: 3,
    title: 'Old licence',
    issuer: 'Example Academy',
    expiryDate: DateTime(2026, 1, 1),
  );
  final forever = aCertificate(id: 4, title: 'Degree', issuer: 'University');
  final all = [cloud, safety, old, forever];

  List<int> ids(CertificateListQuery query) => [
    for (final certificate in query.select(all, today: today)) certificate.id,
  ];

  CertificateListQuery query({
    String search = '',
    bool favoritesOnly = false,
    Set<String> tags = const {},
    Set<String> statuses = const {},
    ListSort? sort,
  }) => CertificateListQuery(
    search: search,
    filters: ListFilters(
      favoritesOnly: favoritesOnly,
      tags: tags,
      own: statuses,
      sort: sort,
    ),
  );

  test('with nothing chosen it keeps the stored order', () {
    expect(ids(query()), [1, 2, 3, 4]);
  });

  test('search finds title, issuer and tags ignoring case', () {
    expect(ids(query(search: 'CLOUD')), [1]);
    expect(ids(query(search: 'example')), [1, 3]);
    expect(ids(query(search: 'health')), [2]);
    expect(ids(query(search: '  ')), [1, 2, 3, 4]);
  });

  test('favorites only keeps the starred', () {
    expect(ids(query(favoritesOnly: true)), [1]);
  });

  test('tags match any of the chosen tags', () {
    expect(ids(query(tags: {'aws', 'health'})), [1, 2]);
  });

  test('status keeps the chosen statuses, worked out from today', () {
    expect(ids(query(statuses: {CertificateStatus.expiringSoon.name})), [2]);
    expect(ids(query(statuses: {CertificateStatus.expired.name})), [3]);
    expect(ids(query(statuses: {CertificateStatus.active.name})), [1, 4]);
    expect(
      ids(
        query(
          statuses: {
            CertificateStatus.expired.name,
            CertificateStatus.expiringSoon.name,
          },
        ),
      ),
      [2, 3],
    );
  });

  test('filters combine', () {
    expect(
      ids(query(search: 'example', statuses: {CertificateStatus.active.name})),
      [1],
    );
  });

  group('sorting', () {
    final named = [
      aCertificate(id: 1, title: 'banana'),
      aCertificate(id: 2, title: 'Apple'),
      aCertificate(id: 3, title: 'cherry'),
    ];
    List<int> sorted(ListSort sort) => [
      for (final certificate in query(sort: sort).select(named, today: today))
        certificate.id,
    ];

    test('title ascending and descending ignore case', () {
      const title = ListSort(SortField.title, SortDirection.ascending);

      expect(sorted(title), [2, 1, 3]);
      expect(sorted(title.withDirection(SortDirection.descending)), [3, 1, 2]);
    });

    test('expiry date ascending puts certificates without one last', () {
      const date = ListSort(SortField.date, SortDirection.ascending);

      expect(ids(query(sort: date)), [3, 2, 1, 4]);
    });

    test('expiry date descending still puts those without one last', () {
      const date = ListSort(SortField.date, SortDirection.descending);

      expect(ids(query(sort: date)), [1, 2, 3, 4]);
    });

    test('created and updated follow their direction', () {
      final dated = [aCertificate(id: 1), aCertificate(id: 2)];
      const created = ListSort(SortField.created, SortDirection.ascending);

      // Equal values fall back to the highest id first.
      expect(
        [
          for (final c in query(sort: created).select(dated, today: today))
            c.id,
        ],
        [2, 1],
      );
    });
  });

  test('tagsOf lists each tag once, alphabetically', () {
    expect(CertificateListQuery.tagsOf(all), ['aws', 'cloud', 'health']);
  });

  test('activeFilterCount counts favorites, tags, statuses and sort', () {
    expect(
      query(
        favoritesOnly: true,
        tags: {'a'},
        statuses: {'expired'},
        sort: ListSort.recentlyUpdated,
      ).activeFilterCount,
      4,
    );
  });

  test('withoutFilters keeps the search only', () {
    expect(
      query(search: 'x', favoritesOnly: true).withoutFilters(),
      query(search: 'x'),
    );
  });
}
