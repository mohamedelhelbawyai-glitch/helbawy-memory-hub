import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/list_sort.dart';
import 'filter_sort_config.dart';

String sortDirectionLabel(AppLocalizations l10n, SortDirection direction) =>
    switch (direction) {
      SortDirection.ascending => l10n.sortAscending,
      SortDirection.descending => l10n.sortDescending,
    };

/// "Updated · Descending": the sort as the owner reads it.
String sortLabel(
  AppLocalizations l10n,
  FilterSortConfig config,
  ListSort sort,
) =>
    '${config.fieldLabel(sort.field)} · '
    '${sortDirectionLabel(l10n, sort.direction)}';
