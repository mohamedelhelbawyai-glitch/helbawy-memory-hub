import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../../utils/typed_text_direction.dart';
import '../../domain/entities/list_filters.dart';
import 'filter_sort_config.dart';
import 'sort_direction_label.dart';

/// The active filters and sort, each removable, and "Clear all".
class ActiveFilterChips extends StatelessWidget {
  const ActiveFilterChips({
    super.key,
    required this.config,
    required this.filters,
    required this.onChanged,
    required this.onClearAll,
  });

  final FilterSortConfig config;
  final ListFilters filters;

  /// Called with the filters left after one chip is removed.
  final ValueChanged<ListFilters> onChanged;
  final VoidCallback onClearAll;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Wrap(
      spacing: AppSpacing.s8,
      runSpacing: AppSpacing.s8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (filters.favoritesOnly)
          _FilterChip(
            label: l10n.listFavoritesOnly,
            onRemoved: () => onChanged(filters.copyWith(favoritesOnly: false)),
          ),
        for (final id in filters.own)
          _FilterChip(
            label: config.ownOptionLabel(id),
            onRemoved: () =>
                onChanged(filters.copyWith(own: {...filters.own}..remove(id))),
          ),
        for (final tag in filters.tags)
          _FilterChip(
            label: '#$tag',
            onRemoved: () => onChanged(
              filters.copyWith(tags: {...filters.tags}..remove(tag)),
            ),
          ),
        if (filters.sort case final sort?)
          _FilterChip(
            label: l10n.listSortChip(sortLabel(l10n, config, sort)),
            onRemoved: () => onChanged(filters.withSort(null)),
          ),
        TextButton(onPressed: onClearAll, child: Text(l10n.listClearAll)),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.label, required this.onRemoved});

  final String label;
  final VoidCallback onRemoved;

  @override
  Widget build(BuildContext context) {
    return InputChip(
      label: Text(label, textDirection: typedTextDirection(label)),
      onDeleted: onRemoved,
      deleteButtonTooltipMessage: AppLocalizations.of(context).listRemoveFilter,
    );
  }
}
