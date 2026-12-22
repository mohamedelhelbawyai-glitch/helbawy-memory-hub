import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/result.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_date_input.dart';
import '../../../../shared/widgets/app_text_input.dart';
import '../../../../shared/widgets/layout/app_page.dart';
import '../../../../shared/widgets/storage_full_banner.dart';
import '../../../../shared/entry_catalog/presentation/widgets/suggesting_tag_editor.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../domain/entities/goal_draft.dart';
import '../../domain/usecases/validate_goal.dart';
import '../bloc/goal_form_bloc.dart';
import 'goal_milestones_editor.dart';
import 'goal_status_chips.dart';
import 'goal_form_progress_slider.dart';

/// The goal form with its fields, banner and actions; editing adds the status chips and, without milestones, the progress slider.
class GoalFormView extends StatelessWidget {
  const GoalFormView({super.key, required this.state, required this.today});

  final GoalFormEditingState state;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<GoalFormBloc>();
    final draft = state.draft;
    void save() => bloc.add(const GoalFormSaveRequestedEvent());
    ValueChanged<String> changed(GoalTextField field) =>
        (value) => bloc.add(GoalFormTextChangedEvent(field, value));

    return AppPage(
      appBar: AppBar(
        title: Text(state.isNew ? l10n.goalsNewTitle : l10n.goalsEditTitle),
      ),
      children: [
        if (state.saveFailure == FailureKind.storageFull)
          StorageFullBanner(onRetry: save),
        Column(
          key: const ValueKey('goal-form-fields'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s16,
          children: [
            AppTextInput(
              key: const ValueKey(GoalTextField.title),
              initialValue: draft.title,
              label: l10n.fieldTitle,
              hint: l10n.goalsHintTitle,
              maxLength: GoalDraft.maxTitleLength,
              autofocus: state.isNew,
              error: state.errors.contains(GoalError.titleRequired)
                  ? l10n.titleRequired
                  : null,
              onChanged: changed(GoalTextField.title),
            ),
            AppTextInput(
              key: const ValueKey(GoalTextField.whyItMatters),
              initialValue: draft.whyItMatters,
              label: l10n.fieldWhyItMatters,
              hint: l10n.goalsHintWhy,
              isOptional: true,
              isMultiline: true,
              onChanged: changed(GoalTextField.whyItMatters),
            ),
            AppTextInput(
              key: const ValueKey(GoalTextField.area),
              initialValue: draft.area,
              label: l10n.fieldArea,
              hint: l10n.goalsHintArea,
              isOptional: true,
              onChanged: changed(GoalTextField.area),
            ),
            AppDateInput(
              label: l10n.fieldTargetDate,
              value: draft.targetDate,
              today: today,
              isOptional: true,
              onChanged: (date) =>
                  bloc.add(GoalFormTargetDateChangedEvent(date)),
            ),
            if (!state.isNew) GoalStatusChips(selected: draft.status),
            GoalMilestonesEditor(draft: draft),
            if (!state.isNew && !draft.hasMilestones)
              GoalFormProgressSlider(progress: draft.progress),
            SuggestingTagEditor(
              tags: draft.tags,
              onAdded: (tag) => bloc.add(GoalFormTagAddedEvent(tag)),
              onRemoved: (tag) => bloc.add(GoalFormTagRemovedEvent(tag)),
            ),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s8,
          children: [
            FilledButton(
              onPressed: state.isSaving ? null : save,
              child: Text(state.isNew ? l10n.save : l10n.saveChanges),
            ),
            OutlinedButton(
              onPressed: state.isSaving
                  ? null
                  : () => Navigator.of(context).maybePop(),
              child: Text(l10n.cancel),
            ),
          ],
        ),
      ],
    );
  }
}
