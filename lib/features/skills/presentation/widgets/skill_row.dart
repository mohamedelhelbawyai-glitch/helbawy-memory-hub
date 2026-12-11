import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/utils/typed_text_direction.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/tag_pill.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/theme_context.dart';
import '../../domain/entities/skill.dart';
import 'skill_favorite_button.dart';
import 'skill_level_indicator.dart';

/// One skill in the list: name, years, level, a few tags and the star. The
/// category is the group heading, so the row leaves it out.
class SkillRow extends StatelessWidget {
  const SkillRow({
    super.key,
    required this.skill,
    required this.onTap,
    required this.onToggleFavorite,
  });

  static const _shownTags = 2;

  final Skill skill;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    final years = skill.yearsOfExperience;
    final hiddenTags = skill.tags.length - _shownTags;
    return AppCard(
      onTap: onTap,
      child: Row(
        spacing: AppSpacing.s12,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.s4,
              children: [
                Text(
                  skill.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textDirection: typedTextDirection(skill.name),
                  style: context.typography.title,
                ),
                if (years > 0)
                  Text(
                    AppLocalizations.of(context).skillYears(years),
                    style: context.typography.caption.copyWith(
                      color: context.colors.mutedForeground,
                    ),
                  ),
                SkillLevelIndicator(skill.level),
                if (skill.tags.isNotEmpty)
                  Wrap(
                    spacing: AppSpacing.s8,
                    runSpacing: AppSpacing.s4,
                    children: [
                      for (final tag in skill.tags.take(_shownTags))
                        TagPill(tag),
                      if (hiddenTags > 0) TagPill('+$hiddenTags'),
                    ],
                  ),
              ],
            ),
          ),
          SkillFavoriteButton(
            isFavorite: skill.isFavorite,
            onPressed: onToggleFavorite,
          ),
        ],
      ),
    );
  }
}
