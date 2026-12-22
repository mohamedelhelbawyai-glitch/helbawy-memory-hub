import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/utils/typed_text_direction.dart';
import '../../../../shared/widgets/labelled_section.dart';
import '../../../../shared/widgets/section_caption.dart';
import '../../../../shared/widgets/tag_pill.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/theme_context.dart';
import '../../domain/entities/skill_detail.dart';
import 'skill_facts_card.dart';
import 'skill_level_section.dart';
import 'skill_linked_certificates_section.dart';

/// Everything about one skill; empty tags, notes and links are left out.
class SkillDetailView extends StatelessWidget {
  const SkillDetailView({super.key, required this.detail});

  final SkillDetail detail;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final skill = detail.skill;
    final notes = skill.notes;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s16,
      children: [
        SectionCaption(l10n.skillsTitle),
        Text(
          skill.name,
          textDirection: typedTextDirection(skill.name),
          style: context.typography.h2,
        ),
        if (skill.tags.isNotEmpty)
          Wrap(
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s8,
            children: [for (final tag in skill.tags) TagPill(tag)],
          ),
        SkillFactsCard(skill: skill),
        SkillLevelSection(skill.level),
        if (notes != null)
          LabelledSection(
            label: l10n.fieldNotes,
            child: Text(
              notes,
              textDirection: typedTextDirection(notes),
              style: context.typography.body,
            ),
          ),
        if (detail.linkedCertificates.isNotEmpty)
          SkillLinkedCertificatesSection(detail.linkedCertificates),
      ],
    );
  }
}
