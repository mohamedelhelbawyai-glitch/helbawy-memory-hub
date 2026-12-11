import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/form_field_label.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/theme_context.dart';
import '../../domain/entities/skill_draft.dart';
import '../bloc/skill_form_bloc.dart';

/// Years of experience, set only with Less and More (0 to 60).
class SkillYearsStepper extends StatelessWidget {
  const SkillYearsStepper({super.key, required this.draft});

  final SkillDraft draft;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<SkillFormBloc>();
    const minimumSize = Size(AppSizes.touchTarget, AppSizes.touchTarget);
    return FormFieldLabel(
      label: l10n.fieldYearsOfExperience,
      isOptional: true,
      child: Row(
        spacing: AppSpacing.s12,
        children: [
          Flexible(
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(minimumSize: minimumSize),
              onPressed: draft.canDecreaseYears
                  ? () => bloc.add(const SkillFormYearsDecreasedEvent())
                  : null,
              child: Text(l10n.skillYearsLess, textAlign: TextAlign.center),
            ),
          ),
          Expanded(
            child: Text(
              l10n.skillYears(draft.yearsOfExperience),
              textAlign: TextAlign.center,
              style: context.typography.body,
            ),
          ),
          // Shrinks and wraps its label at narrow widths and large text.
          Flexible(
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(minimumSize: minimumSize),
              onPressed: draft.canIncreaseYears
                  ? () => bloc.add(const SkillFormYearsIncreasedEvent())
                  : null,
              child: Text(l10n.skillYearsMore, textAlign: TextAlign.center),
            ),
          ),
        ],
      ),
    );
  }
}
