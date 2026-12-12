import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/utils/typed_text_direction.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../domain/entities/learning_list_query.dart';
import '../../domain/entities/learning_priority.dart';
import '../bloc/learning_list_cubit.dart';
import 'learning_labels.dart';

/// The active filters and sort, each removable, and "Clear all".
class LearningFilterChips extends StatelessWidget {
  const LearningFilterChips({
    super.key,
    required this.query,
    required this.tagOptions,
  });

  final LearningListQuery query;

  /// The spelling to show for each tag key.
  final List<LearningTagOption> tagOptions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<LearningListCubit>();
    return Wrap(
      spacing: AppSpacing.s8,
      runSpacing: AppSpacing.s8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (query.favoritesOnly)
          _FilterChip(
            label: l10n.listFavoritesOnly,
            onRemoved: cubit.removeFavoritesOnly,
          ),
        for (final priority in LearningPriority.values)
          if (query.priorities.contains(priority))
            _FilterChip(
              label: learningPriorityLabel(l10n, priority),
              onRemoved: () => cubit.removePriority(priority),
            ),
        for (final option in tagOptions)
          if (query.tags.contains(option.key))
            _FilterChip(
              label: '#${option.label}',
              onRemoved: () => cubit.removeTag(option.key),
            ),
        if (query.sort != LearningSort.priorityThenReviewDate)
          _FilterChip(
            label: l10n.listSortChip(learningSortLabel(l10n, query.sort)),
            onRemoved: cubit.resetSort,
          ),
        TextButton(onPressed: cubit.clearAll, child: Text(l10n.listClearAll)),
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
