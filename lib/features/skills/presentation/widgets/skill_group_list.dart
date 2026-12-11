import 'package:flutter/material.dart';

import '../../../../utils/style/app_dimensions.dart';
import '../../domain/entities/skill_groups.dart';
import 'skill_group_section.dart';

/// The skills by category, in list order.
class SkillGroupList extends StatelessWidget {
  const SkillGroupList({
    super.key,
    required this.groups,
    required this.onToggleFavorite,
  });

  final List<SkillGroup> groups;
  final void Function(int id) onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s24,
      children: [
        for (final group in groups)
          SkillGroupSection(
            key: ValueKey(group.category),
            group: group,
            onToggleFavorite: onToggleFavorite,
          ),
      ],
    );
  }
}
