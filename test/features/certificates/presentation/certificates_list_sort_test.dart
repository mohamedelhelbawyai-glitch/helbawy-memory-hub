import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/features/certificates/domain/usecases/load_certificates.dart';
import 'package:my_hub/features/certificates/domain/usecases/watch_certificates.dart';
import 'package:my_hub/features/certificates/presentation/bloc/certificates_list_cubit.dart';
import 'package:my_hub/shared/list_query/domain/entities/list_filters.dart';
import 'package:my_hub/shared/list_query/domain/entities/list_sort.dart';
import 'package:my_hub/shared/list_query/domain/usecases/load_list_sort.dart';
import 'package:my_hub/shared/list_query/domain/usecases/save_list_sort.dart';

import '../../../support/certificate_fakes.dart';
import '../../../support/fake_list_sort_repository.dart';

void main() {
  late FakeCertificates certificates;
  late FakeListSortRepository sorts;
  late CertificatesListCubit cubit;

  const byTitle = ListSort(SortField.title, SortDirection.ascending);

  CertificatesListCubit build() {
    final cubit = CertificatesListCubit(
      loadCertificates: LoadCertificates(certificates),
      watchCertificates: WatchCertificates(certificates),
      loadSort: LoadListSort(sorts),
      saveSort: SaveListSort(sorts),
    );
    addTearDown(cubit.close);
    return cubit;
  }

  CertificatesListLoadedState loaded() =>
      cubit.state as CertificatesListLoadedState;

  setUp(() {
    certificates = FakeCertificates()
      ..items.addAll([
        aCertificate(id: 1, title: 'Beta'),
        aCertificate(id: 2, title: 'Alpha'),
      ]);
    sorts = FakeListSortRepository();
    cubit = build();
  });

  test('starts with no search, filters or sort', () async {
    await cubit.load();

    expect(loaded().query.search, '');
    expect(loaded().query.filters, const ListFilters());
  });

  test('applies the sort saved last time', () async {
    sorts.saved[ListId.certificates] = byTitle;

    await cubit.load();

    expect(loaded().query.sort, byTitle);
  });

  test('search, filters and sort are kept through a reload', () async {
    await cubit.load();
    cubit.search('alp');
    cubit.applyFilters(const ListFilters(favoritesOnly: true, sort: byTitle));
    certificates.notifyChanged();
    await pumpEventQueue();

    expect(loaded().query.search, 'alp');
    expect(loaded().query.favoritesOnly, isTrue);
    expect(loaded().query.sort, byTitle);
  });

  test('a search typed before the first read still applies', () async {
    cubit.search('alp');

    await cubit.load();

    expect(loaded().query.search, 'alp');
  });

  test('saves a new sort under the certificates list, once', () async {
    await cubit.load();

    cubit.applyFilters(const ListFilters(sort: byTitle));
    cubit.applyFilters(const ListFilters(favoritesOnly: true, sort: byTitle));
    await pumpEventQueue();

    expect(sorts.saves, [(ListId.certificates, byTitle)]);
  });

  test('clearFilters keeps the search and forgets the sort', () async {
    sorts.saved[ListId.certificates] = byTitle;
    await cubit.load();
    cubit.search('alp');

    cubit.clearFilters();
    await pumpEventQueue();

    expect(loaded().query.search, 'alp');
    expect(loaded().query.sort, isNull);
    expect(sorts.saved, isEmpty);
  });

  test('clearAll also empties the search', () async {
    await cubit.load();
    cubit.search('alp');
    cubit.applyFilters(const ListFilters(favoritesOnly: true));

    cubit.clearAll();

    expect(loaded().query.search, '');
    expect(loaded().query.favoritesOnly, isFalse);
  });

  test('a list opened later gets the saved sort but no search', () async {
    await cubit.load();
    cubit.search('alp');
    cubit.applyFilters(const ListFilters(sort: byTitle));
    await pumpEventQueue();

    cubit = build();
    await cubit.load();

    expect(loaded().query.sort, byTitle);
    expect(loaded().query.search, '');
  });
}
