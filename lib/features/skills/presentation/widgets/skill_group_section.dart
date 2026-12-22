import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../navigation/app_routes.dart';
import '../../../../shared/utils/typed_text_direction.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/theme_context.dart';
import '../../domain/entities/skill_groups.dart';
import 'skill_row.dart';

/// One category: its `// heading` and its skills.
class SkillGroupSection extends StatelessWidget {
  const SkillGroupSection({
    super.key,
    required this.group,
    required this.onToggleFavorite,
  });

  final SkillGroup group;
  final void Function(int id) onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    final category =
        group.category ?? AppLocalizations.of(context).skillNoCategory;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s12,
      children: [
        Semantics(
          header: true,
          child: Text(
            '// $category',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textDirection: typedTextDirection(category),
            style: context.typography.caption.copyWith(
              color: context.colors.mutedForeground,
            ),
          ),
        ),
        for (final skill in group.skills)
          SkillRow(
            key: ValueKey(skill.id),
            skill: skill,
            onTap: () => context.go(AppRoutes.skill(skill.id)),
            onToggleFavorite: () => onToggleFavorite(skill.id),
          ),
      ],
    );
  }
}
