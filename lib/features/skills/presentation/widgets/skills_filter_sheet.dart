import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/utils/typed_text_direction.dart';
import '../../../../shared/widgets/labelled_section.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/theme_context.dart';
import '../../domain/entities/name_order.dart';
import '../../domain/entities/skill.dart';
import '../../domain/entities/skill_level.dart';
import '../../domain/entities/skill_list_query.dart';
import 'skill_level_label.dart';
import 'skill_sort_label.dart';

/// Lets the owner choose the sort and filters. Completes with the choice on
/// "Show N", or null when dismissed.
Future<SkillListQuery?> showSkillsFilterSheet(
  BuildContext context, {
  required List<Skill> skills,
  required SkillListQuery query,
  required NameOrder order,
}) => showModalBottomSheet<SkillListQuery>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => _SkillsFilterSheet(
    skills: skills,
    query: query,
    tagOptions: SkillListQuery.tagOptionsOf(skills, order),
  ),
);

class _SkillsFilterSheet extends StatefulWidget {
  const _SkillsFilterSheet({
    required this.skills,
    required this.query,
    required this.tagOptions,
  });

  final List<Skill> skills;
  final SkillListQuery query;
  final List<SkillTagOption> tagOptions;

  @override
  State<_SkillsFilterSheet> createState() => _SkillsFilterSheetState();
}

class _SkillsFilterSheetState extends State<_SkillsFilterSheet> {
  late SkillListQuery _draft = widget.query;

  void _change(SkillListQuery draft) => setState(() => _draft = draft);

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
                for (final sort in SkillSort.values)
                  ChoiceChip(
                    label: Text(skillSortLabel(l10n, sort)),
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
              label: l10n.fieldLevel,
              children: [
                for (final level in SkillLevel.values)
                  FilterChip(
                    label: Text(skillLevelLabel(l10n, level)),
                    selected: _draft.levels.contains(level),
                    onSelected: (_) => _change(
                      _draft.copyWith(levels: _toggled(_draft.levels, level)),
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
              child: Text(l10n.listShowCount(_draft.matchCount(widget.skills))),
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
