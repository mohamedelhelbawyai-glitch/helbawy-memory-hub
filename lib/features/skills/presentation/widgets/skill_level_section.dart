import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/labelled_section.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/theme_context.dart';
import '../../domain/entities/skill_level.dart';
import 'skill_level_indicator.dart';
import 'skill_level_label.dart';

/// The level as segments, with its name beside them.
class SkillLevelSection extends StatelessWidget {
  const SkillLevelSection(this.level, {super.key});

  final SkillLevel level;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return LabelledSection(
      label: l10n.fieldLevel,
      child: Row(
        spacing: AppSpacing.s12,
        children: [
          Expanded(child: SkillLevelIndicator(level)),
          Text(skillLevelLabel(l10n, level), style: context.typography.body),
        ],
      ),
    );
  }
}
