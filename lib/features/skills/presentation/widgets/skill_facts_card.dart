import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/utils/date_format.dart';
import '../../../../shared/utils/typed_text_direction.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/labelled_section.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/theme_context.dart';
import '../../domain/entities/skill.dart';

/// Category, years of experience and last used; a dash for any not set.
class SkillFactsCard extends StatelessWidget {
  const SkillFactsCard({super.key, required this.skill});

  final Skill skill;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final category = skill.category;
    final years = skill.yearsOfExperience;
    final lastUsed = skill.lastUsed;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s12,
        children: [
          _Fact(
            label: l10n.fieldCategory,
            value: category ?? l10n.skillNoValue,
            textDirection: category == null
                ? null
                : typedTextDirection(category),
          ),
          const Divider(),
          _Fact(
            label: l10n.fieldYearsOfExperience,
            value: years > 0 ? l10n.skillYears(years) : l10n.skillNoValue,
          ),
          const Divider(),
          _Fact(
            label: l10n.fieldLastUsed,
            value: lastUsed == null
                ? l10n.skillNoValue
                : formatShortDate(context, lastUsed),
          ),
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.label, required this.value, this.textDirection});

  final String label;
  final String value;
  final TextDirection? textDirection;

  @override
  Widget build(BuildContext context) {
    return LabelledSection(
      label: label,
      child: Text(
        value,
        textDirection: textDirection,
        style: context.typography.body,
      ),
    );
  }
}
