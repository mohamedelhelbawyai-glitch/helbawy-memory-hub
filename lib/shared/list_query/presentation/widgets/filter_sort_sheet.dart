import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/theme_context.dart';
import '../../../utils/typed_text_direction.dart';
import '../../../widgets/labelled_section.dart';
import '../../../widgets/option_row.dart';
import '../../domain/entities/list_filters.dart';
import '../../domain/entities/list_sort.dart';
import 'filter_sort_config.dart';
import 'sort_direction_label.dart';

/// Lets the owner choose the sort and filters. Completes with the choice on
/// "Show N", or null when dismissed.
Future<ListFilters?> showFilterSortSheet(
  BuildContext context, {
  required FilterSortConfig config,
  required ListFilters filters,
  required List<String> tags,
  required int Function(ListFilters filters) countFor,
}) => showModalBottomSheet<ListFilters>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => _FilterSortSheet(
    config: config,
    filters: filters,
    tags: tags,
    countFor: countFor,
  ),
);

class _FilterSortSheet extends StatefulWidget {
  const _FilterSortSheet({
    required this.config,
    required this.filters,
    required this.tags,
    required this.countFor,
  });

  final FilterSortConfig config;
  final ListFilters filters;
  final List<String> tags;
  final int Function(ListFilters filters) countFor;

  @override
  State<_FilterSortSheet> createState() => _FilterSortSheetState();
}

class _FilterSortSheetState extends State<_FilterSortSheet> {
  late ListFilters _draft = widget.filters;

  void _change(ListFilters draft) => setState(() => _draft = draft);

  Set<String> _toggled(Set<String> chosen, String value) =>
      chosen.contains(value)
      ? ({...chosen}..remove(value))
      : {...chosen, value};

  /// A title and a date start with the first (A to Z, soonest); created and
  /// updated start with the newest.
  ListSort _sortOf(SortField field) {
    final current = _draft.sort;
    if (current != null) return current.withField(field);
    return ListSort(
      field,
      field == SortField.title || field == SortField.date
          ? SortDirection.ascending
          : SortDirection.descending,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final config = widget.config;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.s16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s16,
          children: [
            Text(l10n.listFilterSort, style: context.typography.title),
            LabelledSection(
              label: l10n.listSortBy,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.s8,
                children: [
                  for (final field in config.sortFields)
                    OptionRow(
                      label: config.fieldLabel(field),
                      isSelected: _draft.sort?.field == field,
                      onTap: () => _change(_draft.withSort(_sortOf(field))),
                    ),
                ],
              ),
            ),
            if (_draft.sort case final sort?)
              LabelledSection(
                label: l10n.sortDirectionLabel,
                child: Wrap(
                  spacing: AppSpacing.s8,
                  runSpacing: AppSpacing.s8,
                  children: [
                    for (final direction in SortDirection.values)
                      ChoiceChip(
                        label: Text(sortDirectionLabel(l10n, direction)),
                        selected: sort.direction == direction,
                        onSelected: (_) => _change(
                          _draft.withSort(sort.withDirection(direction)),
                        ),
                      ),
                  ],
                ),
              ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                l10n.listFavoritesOnly,
                style: context.typography.button,
              ),
              value: _draft.favoritesOnly,
              onChanged: (isOn) =>
                  _change(_draft.copyWith(favoritesOnly: isOn)),
            ),
            if (config.ownLabel case final label?
                when config.ownOptions.isNotEmpty)
              LabelledSection(
                label: label,
                child: Wrap(
                  spacing: AppSpacing.s8,
                  runSpacing: AppSpacing.s8,
                  children: [
                    for (final option in config.ownOptions)
                      FilterChip(
                        label: Text(
                          option.label,
                          textDirection: typedTextDirection(option.label),
                        ),
                        selected: _draft.own.contains(option.id),
                        onSelected: (_) => _change(
                          _draft.copyWith(own: _toggled(_draft.own, option.id)),
                        ),
                      ),
                  ],
                ),
              ),
            if (widget.tags.isNotEmpty)
              LabelledSection(
                label: l10n.fieldTags,
                child: Wrap(
                  spacing: AppSpacing.s8,
                  runSpacing: AppSpacing.s8,
                  children: [
                    for (final tag in widget.tags)
                      FilterChip(
                        label: Text(
                          '#$tag',
                          textDirection: typedTextDirection(tag),
                        ),
                        selected: _draft.tags.contains(tag),
                        onSelected: (_) => _change(
                          _draft.copyWith(tags: _toggled(_draft.tags, tag)),
                        ),
                      ),
                  ],
                ),
              ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(_draft),
              child: Text(l10n.listShowCount(widget.countFor(_draft))),
            ),
            TextButton(
              onPressed: _draft.isEmpty
                  ? null
                  : () => _change(const ListFilters()),
              child: Text(l10n.listClearAll),
            ),
          ],
        ),
      ),
    );
  }
}
