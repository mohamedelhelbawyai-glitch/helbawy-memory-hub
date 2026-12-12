import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/utils/typed_text_direction.dart';
import '../../../../shared/widgets/labelled_section.dart';
import '../../../../shared/widgets/section_caption.dart';
import '../../../../shared/widgets/tag_pill.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/theme_context.dart';
import '../../domain/entities/learning_stage.dart';
import '../bloc/learning_topic_detail_cubit.dart';
import 'learning_linked_skill_section.dart';
import 'learning_notes_section.dart';
import 'learning_priority_badge.dart';
import 'learning_resource_links_section.dart';
import 'learning_stage_section.dart';
import 'learning_topic_facts_card.dart';

/// Full detail view of one learning topic; optional empty sections are hidden.
class LearningTopicDetailView extends StatelessWidget {
  const LearningTopicDetailView({
    super.key,
    required this.state,
    required this.onStageSelected,
    required this.onNotesChanged,
    required this.onSaveNotes,
    required this.onOpenLink,
    this.onAddAsSkill,
  });

  final LearningTopicDetailLoadedState state;
  final ValueChanged<LearningStage> onStageSelected;
  final ValueChanged<String> onNotesChanged;
  final VoidCallback onSaveNotes;
  final ValueChanged<String> onOpenLink;
  final VoidCallback? onAddAsSkill;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final detail = state.detail;
    final topic = detail.topic;
    final whatToCover = topic.whatToCover;
    final showLinkedSection =
        detail.linkedSkill != null ||
        (detail.canAddAsSkill && onAddAsSkill != null);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s16,
      children: [
        Row(
          spacing: AppSpacing.s8,
          children: [
            LearningPriorityBadge(topic.priority),
            Expanded(child: SectionCaption(l10n.learningTitle)),
          ],
        ),
        Text(
          topic.title,
          textDirection: typedTextDirection(topic.title),
          style: context.typography.h2,
        ),
        if (topic.tags.isNotEmpty)
          Wrap(
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s8,
            children: [for (final tag in topic.tags) TagPill(tag)],
          ),
        LearningTopicFactsCard(topic: topic),
        LearningStageSection(
          stage: topic.stage,
          stageChangedAt: topic.stageChangedAt,
          isSaving: state.isSavingStage,
          onStageSelected: onStageSelected,
        ),
        if (showLinkedSection)
          LearningLinkedSkillSection(
            detail: detail,
            onAddAsSkill: onAddAsSkill,
          ),
        if (topic.resourceLinks.isNotEmpty)
          LearningResourceLinksSection(
            links: topic.resourceLinks,
            onOpen: onOpenLink,
          ),
        if (whatToCover != null)
          LabelledSection(
            label: l10n.fieldWhatToCover,
            child: Text(
              whatToCover,
              textDirection: typedTextDirection(whatToCover),
              style: context.typography.body,
            ),
          ),
        LearningNotesSection(
          notesDraft: state.notesDraft,
          syncVersion: state.notesSyncVersion,
          hasUnsavedNotes: state.hasUnsavedNotes,
          isSaving: state.isSavingNotes,
          saveFailure: state.notesSaveFailure,
          onChanged: onNotesChanged,
          onSave: onSaveNotes,
        ),
      ],
    );
  }
}
