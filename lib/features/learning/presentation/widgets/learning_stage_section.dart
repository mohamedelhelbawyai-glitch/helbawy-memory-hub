import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/utils/date_format.dart';
import '../../../../shared/widgets/labelled_section.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/theme_context.dart';
import '../../domain/entities/learning_stage.dart';
import 'learning_labels.dart';

/// Immediate 3-option stage control plus optional stage-change date caption.
class LearningStageSection extends StatelessWidget {
  const LearningStageSection({
    super.key,
    required this.stage,
    required this.stageChangedAt,
    required this.isSaving,
    required this.onStageSelected,
  });

  /// Long stage names wrap inside their segment at narrow widths.
  static const _labelLines = 2;

  final LearningStage stage;
  final DateTime? stageChangedAt;
  final bool isSaving;
  final ValueChanged<LearningStage> onStageSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final changedAt = stageChangedAt;
    return LabelledSection(
      label: l10n.fieldStage,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s8,
        children: [
          SegmentedButton<LearningStage>(
            showSelectedIcon: false,
            segments: [
              for (final option in LearningStage.values)
                ButtonSegment(
                  value: option,
                  label: Text(
                    learningStageLabel(l10n, option),
                    maxLines: _labelLines,
                    textAlign: TextAlign.center,
                  ),
                ),
            ],
            selected: {stage},
            onSelectionChanged: isSaving
                ? null
                : (stages) => onStageSelected(stages.single),
          ),
          if (changedAt != null)
            Text(
              l10n.learningStageUpdated(formatShortDate(context, changedAt)),
              style: context.typography.caption.copyWith(
                color: context.colors.mutedForeground,
              ),
            ),
        ],
      ),
    );
  }
}
