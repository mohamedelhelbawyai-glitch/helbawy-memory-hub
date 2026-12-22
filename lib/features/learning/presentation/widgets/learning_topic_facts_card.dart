import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/utils/date_format.dart';
import '../../../../shared/utils/typed_text_direction.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/labelled_section.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/theme_context.dart';
import '../../domain/entities/learning_topic.dart';
import 'learning_labels.dart';

/// Source, priority and review date; a dash for any unset optional field.
class LearningTopicFactsCard extends StatelessWidget {
  const LearningTopicFactsCard({super.key, required this.topic});

  final LearningTopic topic;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final source = topic.source;
    final reviewOn = topic.reviewOn;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s12,
        children: [
          _Fact(
            label: l10n.fieldSource,
            value: source ?? l10n.learningNoValue,
            textDirection: source == null ? null : typedTextDirection(source),
          ),
          const Divider(),
          _Fact(
            label: l10n.fieldPriority,
            value: learningPriorityLabel(l10n, topic.priority),
          ),
          const Divider(),
          _Fact(
            label: l10n.fieldReviewOn,
            value: reviewOn == null
                ? l10n.learningNoValue
                : formatShortDate(context, reviewOn),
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
