import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../navigation/app_routes.dart';
import '../../../../shared/utils/typed_text_direction.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../../../shared/widgets/labelled_section.dart';
import '../../../../utils/assets/app_assets_icons.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/theme_context.dart';
import '../../domain/entities/learning_topic_detail.dart';
import 'learning_labels.dart';

/// Shows the linked skill tile when visible, or the "Add as skill" action on
/// an unlinked Learned topic once wired.
class LearningLinkedSkillSection extends StatelessWidget {
  const LearningLinkedSkillSection({
    super.key,
    required this.detail,
    this.onAddAsSkill,
  });

  final LearningTopicDetail detail;
  final VoidCallback? onAddAsSkill;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final skill = detail.linkedSkill;
    if (skill != null) {
      return LabelledSection(
        label: l10n.learningLinkedSkill,
        child: AppCard(
          onTap: () => context.push(AppRoutes.skill(skill.id)),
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
                      textDirection: typedTextDirection(skill.name),
                      style: context.typography.body,
                    ),
                    Text(
                      linkedSkillLevelLabel(l10n, skill.level),
                      style: context.typography.caption.copyWith(
                        color: context.colors.mutedForeground,
                      ),
                    ),
                  ],
                ),
              ),
              const AppIcon(AppAssetsIcons.chevronRight),
            ],
          ),
        ),
      );
    }
    if (detail.canAddAsSkill && onAddAsSkill != null) {
      return OutlinedButton.icon(
        onPressed: onAddAsSkill,
        icon: const AppIcon(AppAssetsIcons.zap),
        label: Text(l10n.learningAddAsSkillAction),
      );
    }
    return const SizedBox.shrink();
  }
}
