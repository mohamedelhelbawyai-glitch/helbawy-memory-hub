import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/utils/typed_text_direction.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../domain/entities/skill_list_query.dart';
import '../bloc/skills_list_cubit.dart';
import 'skill_level_label.dart';
import 'skill_sort_label.dart';

/// The active filters and sort, each removable, and "Clear all".
class SkillsFilterChips extends StatelessWidget {
  const SkillsFilterChips({
    super.key,
    required this.query,
    required this.tagOptions,
  });

  final SkillListQuery query;

  /// The spelling to show for each tag key.
  final List<SkillTagOption> tagOptions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<SkillsListCubit>();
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
        for (final level in query.levels)
          _FilterChip(
            label: skillLevelLabel(l10n, level),
            onRemoved: () => cubit.removeLevel(level),
          ),
        for (final option in tagOptions)
          if (query.tags.contains(option.key))
            _FilterChip(
              label: '#${option.label}',
              onRemoved: () => cubit.removeTag(option.key),
            ),
        if (query.sort != SkillSort.nameAToZ)
          _FilterChip(
            label: l10n.listSortChip(skillSortLabel(l10n, query.sort)),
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
