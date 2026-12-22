import '../../domain/entities/list_sort.dart';

/// One choice in a list's own filter group, such as a certificate status.
final class FilterOption {
  const FilterOption(this.id, this.label);

  final String id;
  final String label;
}

/// What a list offers in "Filter and sort": its sort fields and, if it has
/// one, its own filter group. The labels are already translated.
final class FilterSortConfig {
  const FilterSortConfig({
    required this.sortFields,
    required this.fieldLabel,
    this.ownLabel,
    this.ownOptions = const [],
  });

  final List<SortField> sortFields;
  final String Function(SortField field) fieldLabel;
  final String? ownLabel;
  final List<FilterOption> ownOptions;

  String ownOptionLabel(String id) =>
      ownOptions
          .where((option) => option.id == id)
          .map((option) => option.label)
          .firstOrNull ??
      id;
}
