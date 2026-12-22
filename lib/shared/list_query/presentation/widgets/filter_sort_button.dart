import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../utils/assets/app_assets_icons.dart';
import '../../../widgets/app_icon.dart';
import '../../domain/entities/list_filters.dart';
import 'filter_sort_config.dart';
import 'filter_sort_sheet.dart';

/// Opens "Filter and sort" and shows how many filters are on.
class FilterSortButton extends StatelessWidget {
  const FilterSortButton({
    super.key,
    required this.config,
    required this.filters,
    required this.tags,
    required this.countFor,
    required this.onApplied,
  });

  final FilterSortConfig config;
  final ListFilters filters;

  /// Every tag used in the list, to choose from.
  final List<String> tags;

  /// How many entries the list would show with the given filters.
  final int Function(ListFilters filters) countFor;
  final ValueChanged<ListFilters> onApplied;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final count = filters.activeCount;
    return OutlinedButton.icon(
      onPressed: () => _choose(context),
      icon: const AppIcon(AppAssetsIcons.listFilter),
      label: Text(
        count > 0 ? l10n.listFilterSortCount(count) : l10n.listFilterSort,
      ),
    );
  }

  Future<void> _choose(BuildContext context) async {
    final chosen = await showFilterSortSheet(
      context,
      config: config,
      filters: filters,
      tags: tags,
      countFor: countFor,
    );
    if (chosen != null && context.mounted) onApplied(chosen);
  }
}
