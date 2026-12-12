import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/result.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_date_input.dart';
import '../../../../shared/widgets/app_text_input.dart';
import '../../../../shared/widgets/layout/app_page.dart';
import '../../../../shared/widgets/storage_full_banner.dart';
import '../../../../shared/widgets/tag_editor.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../domain/entities/learning_topic_draft.dart';
import '../bloc/learning_topic_form_bloc.dart';
import 'learning_priority_picker.dart';
import 'learning_resource_links_editor.dart';
import 'learning_stage_picker.dart';

/// New or Edit learning topic form with fields, storage banner, and actions.
class LearningTopicFormView extends StatelessWidget {
  const LearningTopicFormView({
    super.key,
    required this.state,
    required this.today,
  });

  final LearningTopicFormEditingState state;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<LearningTopicFormBloc>();
    final draft = state.draft;
    void save() => bloc.add(const LearningTopicFormSaveRequestedEvent());
    ValueChanged<String> changed(LearningTextField field) =>
        (value) => bloc.add(LearningTopicFormTextChangedEvent(field, value));

    return AppPage(
      appBar: AppBar(
        title: Text(
          state.isNew ? l10n.learningNewTitle : l10n.learningEditTitle,
        ),
      ),
      children: [
        if (state.saveFailure == FailureKind.storageFull)
          StorageFullBanner(onRetry: save),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s16,
          children: [
            AppTextInput(
              key: const ValueKey(LearningTextField.title),
              initialValue: draft.title,
              label: l10n.fieldTitle,
              hint: l10n.learningHintTitle,
              maxLength: LearningTopicDraft.maxTitleLength,
              autofocus: state.isNew,
              error: state.validation.titleRequired ? l10n.titleRequired : null,
              onChanged: changed(LearningTextField.title),
            ),
            AppTextInput(
              key: const ValueKey(LearningTextField.source),
              initialValue: draft.source,
              label: l10n.fieldSource,
              hint: l10n.learningHintSource,
              isOptional: true,
              onChanged: changed(LearningTextField.source),
            ),
            AppTextInput(
              key: const ValueKey(LearningTextField.whatToCover),
              initialValue: draft.whatToCover,
              label: l10n.fieldWhatToCover,
              hint: l10n.learningHintWhatToCover,
              isOptional: true,
              isMultiline: true,
              onChanged: changed(LearningTextField.whatToCover),
            ),
            LearningResourceLinksEditor(
              links: draft.links,
              invalidLinkKeys: state.validation.invalidLinkKeys,
            ),
            LearningPriorityPicker(selected: draft.priority),
            AppDateInput(
              label: l10n.fieldReviewOn,
              value: draft.reviewOn,
              today: today,
              isOptional: true,
              onChanged: (date) =>
                  bloc.add(LearningTopicFormReviewOnChangedEvent(date)),
            ),
            if (!state.isNew) LearningStagePicker(selected: draft.stage),
            TagEditor(
              tags: draft.tags,
              onAdded: (tag) => bloc.add(LearningTopicFormTagAddedEvent(tag)),
              onRemoved: (tag) =>
                  bloc.add(LearningTopicFormTagRemovedEvent(tag)),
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
