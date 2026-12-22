import 'list_sort.dart';

/// Comparisons shared by the lists. Ties are broken by the caller, in a fixed
/// order that does not follow the direction.
abstract final class ListOrdering {
  /// Titles ignoring case.
  static int byTitle(String a, String b, SortDirection direction) =>
      _directed(a.toLowerCase().compareTo(b.toLowerCase()), direction);

  static int byTime(DateTime a, DateTime b, SortDirection direction) =>
      _directed(a.compareTo(b), direction);

  /// A missing date goes last whichever way the list is sorted.
  static int byOptionalDate(DateTime? a, DateTime? b, SortDirection direction) {
    if (a == null && b == null) return 0;
    if (a == null) return 1;
    if (b == null) return -1;
    return _directed(a.compareTo(b), direction);
  }

  static int _directed(int comparison, SortDirection direction) =>
      direction == SortDirection.ascending ? comparison : -comparison;
}
