import '../../../../shared/list_query/domain/entities/list_filters.dart';
import '../../../../shared/list_query/domain/entities/list_ordering.dart';
import '../../../../shared/list_query/domain/entities/list_sort.dart';
import 'certificate.dart';
import 'certificate_status.dart';

/// What the Certificates list shows: narrowed by search and filters, in the
/// order the owner chose. With no sort chosen the list keeps its stored order.
final class CertificateListQuery {
  const CertificateListQuery({
    this.search = '',
    this.filters = const ListFilters(),
  });

  final String search;

  /// Favorites, tags, statuses (the certificate's own field) and the sort.
  final ListFilters filters;

  bool get favoritesOnly => filters.favoritesOnly;
  Set<String> get tags => filters.tags;

  /// Names of the chosen [CertificateStatus] values.
  Set<String> get statuses => filters.own;
  ListSort? get sort => filters.sort;

  bool matches(Certificate certificate, {required DateTime today}) {
    if (favoritesOnly && !certificate.isFavorite) return false;
    if (tags.isNotEmpty && !certificate.tags.any(tags.contains)) return false;
    if (statuses.isNotEmpty && !_hasChosenStatus(certificate, today)) {
      return false;
    }
    final words = search.trim().toLowerCase();
    return words.isEmpty ||
        certificate.title.toLowerCase().contains(words) ||
        certificate.issuer.toLowerCase().contains(words) ||
        certificate.tags.any((tag) => tag.toLowerCase().contains(words));
  }

  bool _hasChosenStatus(Certificate certificate, DateTime today) =>
      statuses.contains(
        CertificateStatus.of(certificate.expiryDate, today: today).name,
      );

  List<Certificate> select(
    List<Certificate> certificates, {
    required DateTime today,
  }) {
    final shown = [
      for (final certificate in certificates)
        if (matches(certificate, today: today)) certificate,
    ];
    final order = sort;
    return order == null
        ? shown
        : (shown..sort((a, b) => _compare(order, a, b)));
  }

  int _compare(ListSort order, Certificate a, Certificate b) {
    final primary = switch (order.field) {
      SortField.title => ListOrdering.byTitle(
        a.title,
        b.title,
        order.direction,
      ),
      SortField.created => ListOrdering.byTime(
        a.createdAt,
        b.createdAt,
        order.direction,
      ),
      SortField.updated => ListOrdering.byTime(
        a.updatedAt,
        b.updatedAt,
        order.direction,
      ),
      SortField.date => ListOrdering.byOptionalDate(
        a.expiryDate,
        b.expiryDate,
        order.direction,
      ),
    };
    return primary != 0 ? primary : _tieBreak(a, b);
  }

  /// Newest updated, then highest id, whatever the direction.
  static int _tieBreak(Certificate a, Certificate b) {
    final updated = b.updatedAt.compareTo(a.updatedAt);
    return updated != 0 ? updated : b.id.compareTo(a.id);
  }

  /// Every tag used by the certificates, once each, alphabetically.
  static List<String> tagsOf(List<Certificate> certificates) =>
      {for (final certificate in certificates) ...certificate.tags}.toList()
        ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));

  int get activeFilterCount => filters.activeCount;

  /// Drops favorites, tags, statuses and sort; keeps the search.
  CertificateListQuery withoutFilters() => CertificateListQuery(search: search);

  CertificateListQuery copyWith({String? search, ListFilters? filters}) =>
      CertificateListQuery(
        search: search ?? this.search,
        filters: filters ?? this.filters,
      );

  @override
  bool operator ==(Object other) =>
      other is CertificateListQuery &&
      search == other.search &&
      filters == other.filters;

  @override
  int get hashCode => Object.hash(search, filters);
}
