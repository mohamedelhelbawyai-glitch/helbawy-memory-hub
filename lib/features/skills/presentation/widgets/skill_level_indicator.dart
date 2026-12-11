import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/theme_context.dart';
import '../../domain/entities/skill_level.dart';
import 'skill_level_label.dart';

/// A skill's level as three segments, filled from the start of the line, so
/// Arabic fills from the right. Screen readers hear the level name.
class SkillLevelIndicator extends StatelessWidget {
  const SkillLevelIndicator(this.level, {super.key});

  final SkillLevel level;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    return Semantics(
      label: l10n.skillLevelSemantics(skillLevelLabel(l10n, level)),
      excludeSemantics: true,
      child: Row(
        spacing: AppSpacing.s4,
        children: [
          for (var segment = 0; segment < SkillLevel.segments; segment++)
            Expanded(
              child: SizedBox(
                height: AppSizes.progressHeight,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: segment < level.filledSegments
                        ? colors.primary
                        : colors.border,
                    borderRadius: AppRadius.fullAll,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
