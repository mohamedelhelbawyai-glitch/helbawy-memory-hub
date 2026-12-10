import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/utils/typed_text_direction.dart';
import '../../../../shared/widgets/labelled_section.dart';
import '../../../../shared/widgets/option_row.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/theme_context.dart';
import '../../domain/entities/goal.dart';
import '../../domain/entities/goal_list_query.dart';
import 'goal_sort_label.dart';

/// Lets the owner choose the sort and filters. Completes with the choice on
/// "Show N", or null when dismissed.
Future<GoalListQuery?> showGoalsFilterSheet(
  BuildContext context, {
  required List<Goal> goals,
  required GoalListQuery query,
}) => showModalBottomSheet<GoalListQuery>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => _GoalsFilterSheet(goals: goals, query: query),
);

class _GoalsFilterSheet extends StatefulWidget {
  const _GoalsFilterSheet({required this.goals, required this.query});

  final List<Goal> goals;
  final GoalListQuery query;

  @override
  State<_GoalsFilterSheet> createState() => _GoalsFilterSheetState();
}

class _GoalsFilterSheetState extends State<_GoalsFilterSheet> {
  late GoalListQuery _draft = widget.query;

  void _change(GoalListQuery draft) => setState(() => _draft = draft);

  Set<String> _toggled(String tag) => _draft.tags.contains(tag)
      ? ({..._draft.tags}..remove(tag))
      : {..._draft.tags, tag};

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tags = GoalListQuery.tagsOf(widget.goals);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.s16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s16,
          children: [
            Text(l10n.listFilterSort, style: context.typography.title),
            _SortOptions(
              selected: _draft.sort,
              onSelected: (sort) => _change(_draft.copyWith(sort: sort)),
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
            if (tags.isNotEmpty)
              _TagOptions(
                tags: tags,
                selected: _draft.tags,
                onToggled: (tag) =>
                    _change(_draft.copyWith(tags: _toggled(tag))),
              ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(_draft),
              child: Text(
                l10n.listShowCount(_draft.select(widget.goals).length),
              ),
            ),
            TextButton(
              onPressed: () => _change(_draft.withoutFilters()),
              child: Text(l10n.listClearAll),
            ),
          ],
        ),
      ),
    );
  }
}

class _SortOptions extends StatelessWidget {
  const _SortOptions({required this.selected, required this.onSelected});

  final GoalSort selected;
  final ValueChanged<GoalSort> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return LabelledSection(
      label: l10n.listSortBy,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s8,
        children: [
          for (final sort in GoalSort.values)
            OptionRow(
              label: goalSortLabel(l10n, sort),
              isSelected: sort == selected,
              onTap: () => onSelected(sort),
            ),
        ],
      ),
    );
  }
}

class _TagOptions extends StatelessWidget {
  const _TagOptions({
    required this.tags,
    required this.selected,
    required this.onToggled,
  });

  final List<String> tags;
  final Set<String> selected;
  final ValueChanged<String> onToggled;

  @override
  Widget build(BuildContext context) {
    return LabelledSection(
      label: AppLocalizations.of(context).fieldTags,
      child: Wrap(
        spacing: AppSpacing.s8,
        runSpacing: AppSpacing.s8,
        children: [
          for (final tag in tags)
            FilterChip(
              label: Text('#$tag', textDirection: typedTextDirection(tag)),
              selected: selected.contains(tag),
              onSelected: (_) => onToggled(tag),
            ),
        ],
      ),
    );
  }
}
