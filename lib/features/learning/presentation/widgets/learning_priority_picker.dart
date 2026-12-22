import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/form_field_label.dart';
import '../../domain/entities/learning_priority.dart';
import '../bloc/learning_topic_form_bloc.dart';
import 'learning_labels.dart';

/// The three priorities as one segmented choice.
class LearningPriorityPicker extends StatelessWidget {
  const LearningPriorityPicker({super.key, required this.selected});

  static const _labelLines = 2;

  final LearningPriority selected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<LearningTopicFormBloc>();
    return FormFieldLabel(
      label: l10n.fieldPriority,
      child: SegmentedButton<LearningPriority>(
        showSelectedIcon: false,
        segments: [
          for (final priority in LearningPriority.values)
            ButtonSegment(
              value: priority,
              label: Text(
                learningPriorityLabel(l10n, priority),
                maxLines: _labelLines,
                textAlign: TextAlign.center,
              ),
            ),
        ],
        selected: {selected},
        onSelectionChanged: (priorities) =>
            bloc.add(LearningTopicFormPriorityChangedEvent(priorities.single)),
      ),
    );
  }
}
