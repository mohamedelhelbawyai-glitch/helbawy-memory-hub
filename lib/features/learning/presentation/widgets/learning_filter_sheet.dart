import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/utils/typed_text_direction.dart';
import '../../../../shared/widgets/labelled_section.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/theme_context.dart';
import '../../domain/entities/learning_list_query.dart';
import '../../domain/entities/learning_priority.dart';
import '../../domain/entities/learning_title_order.dart';
import '../../domain/entities/learning_topic.dart';
import 'learning_labels.dart';

/// Lets the owner choose the sort and filters for To learn. Completes with the
/// choice on "Show N", or null when dismissed.
Future<LearningListQuery?> showLearningFilterSheet(
  BuildContext context, {
  required List<LearningTopic> topics,
  required LearningListQuery query,
  required LearningTitleOrder order,
}) => showModalBottomSheet<LearningListQuery>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => _LearningFilterSheet(
    topics: topics,
    query: query,
    tagOptions: LearningListQuery.tagOptionsOf(topics, order),
  ),
);

class _LearningFilterSheet extends StatefulWidget {
  const _LearningFilterSheet({
    required this.topics,
    required this.query,
    required this.tagOptions,
  });

  final List<LearningTopic> topics;
  final LearningListQuery query;
  final List<LearningTagOption> tagOptions;

  @override
  State<_LearningFilterSheet> createState() => _LearningFilterSheetState();
}

class _LearningFilterSheetState extends State<_LearningFilterSheet> {
  late LearningListQuery _draft = widget.query;

  void _change(LearningListQuery draft) => setState(() => _draft = draft);

  Set<T> _toggled<T>(Set<T> values, T value) => values.contains(value)
      ? ({...values}..remove(value))
      : {...values, value};

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.s16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s16,
          children: [
            Text(l10n.listFilterSort, style: context.typography.title),
            _ChipSection(
              label: l10n.listSortBy,
              children: [
                for (final sort in LearningSort.values)
                  ChoiceChip(
                    label: Text(learningSortLabel(l10n, sort)),
                    selected: _draft.sort == sort,
                    onSelected: (_) => _change(_draft.copyWith(sort: sort)),
                  ),
              ],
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
            _ChipSection(
              label: l10n.fieldPriority,
              children: [
                for (final priority in LearningPriority.values)
                  FilterChip(
                    label: Text(learningPriorityLabel(l10n, priority)),
                    selected: _draft.priorities.contains(priority),
                    onSelected: (_) => _change(
                      _draft.copyWith(
                        priorities: _toggled(_draft.priorities, priority),
                      ),
                    ),
                  ),
              ],
            ),
            if (widget.tagOptions.isNotEmpty)
              _ChipSection(
                label: l10n.fieldTags,
                children: [
                  for (final option in widget.tagOptions)
                    FilterChip(
                      label: Text(
                        '#${option.label}',
                        textDirection: typedTextDirection(option.label),
                      ),
                      selected: _draft.tags.contains(option.key),
                      onSelected: (_) => _change(
                        _draft.copyWith(
                          tags: _toggled(_draft.tags, option.key),
                        ),
                      ),
                    ),
                ],
              ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(_draft),
              child: Text(l10n.listShowCount(_draft.matchCount(widget.topics))),
            ),
            TextButton(
              onPressed: () => _change(_draft.cleared()),
              child: Text(l10n.listClearAll),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChipSection extends StatelessWidget {
  const _ChipSection({required this.label, required this.children});

  final String label;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LabelledSection(
      label: label,
      child: Wrap(
        spacing: AppSpacing.s8,
        runSpacing: AppSpacing.s8,
        children: children,
      ),
    );
  }
}
