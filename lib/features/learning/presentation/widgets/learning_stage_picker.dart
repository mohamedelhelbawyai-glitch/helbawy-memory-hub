import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/form_field_label.dart';
import '../../domain/entities/learning_stage.dart';
import '../bloc/learning_topic_form_bloc.dart';
import 'learning_labels.dart';

/// The three stages as one segmented choice on the Edit form.
class LearningStagePicker extends StatelessWidget {
  const LearningStagePicker({super.key, required this.selected});

  static const _labelLines = 2;

  final LearningStage selected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<LearningTopicFormBloc>();
    return FormFieldLabel(
      label: l10n.fieldStage,
      child: SegmentedButton<LearningStage>(
        showSelectedIcon: false,
        segments: [
          for (final stage in LearningStage.values)
            ButtonSegment(
              value: stage,
              label: Text(
                learningStageLabel(l10n, stage),
                maxLines: _labelLines,
                textAlign: TextAlign.center,
              ),
            ),
        ],
        selected: {selected},
        onSelectionChanged: (stages) =>
            bloc.add(LearningTopicFormStageChangedEvent(stages.single)),
      ),
    );
  }
}
