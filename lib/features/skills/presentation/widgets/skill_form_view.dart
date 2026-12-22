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
import '../../domain/entities/skill_draft.dart';
import '../../domain/usecases/validate_skill.dart';
import '../bloc/skill_form_bloc.dart';
import 'skill_level_picker.dart';
import 'skill_linked_certificates_editor.dart';
import 'skill_years_stepper.dart';

/// The skill form with its fields, banner and actions. Last used ends [today].
class SkillFormView extends StatelessWidget {
  const SkillFormView({super.key, required this.state, required this.today});

  final SkillFormEditingState state;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<SkillFormBloc>();
    final draft = state.draft;
    void save() => bloc.add(const SkillFormSaveRequestedEvent());
    ValueChanged<String> changed(SkillTextField field) =>
        (value) => bloc.add(SkillFormTextChangedEvent(field, value));

    return AppPage(
      appBar: AppBar(
        title: Text(state.isNew ? l10n.skillsNewTitle : l10n.skillsEditTitle),
      ),
      children: [
        if (state.saveFailure == FailureKind.storageFull)
          StorageFullBanner(onRetry: save),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s16,
          children: [
            AppTextInput(
              key: const ValueKey(SkillTextField.name),
              initialValue: draft.name,
              label: l10n.fieldName,
              hint: l10n.skillsHintName,
              maxLength: SkillDraft.maxNameLength,
              autofocus: state.isNew,
              error: state.errors.contains(SkillError.nameRequired)
                  ? l10n.nameRequired
                  : null,
              onChanged: changed(SkillTextField.name),
            ),
            AppTextInput(
              key: const ValueKey(SkillTextField.category),
              initialValue: draft.category,
              label: l10n.fieldCategory,
              hint: l10n.skillsHintCategory,
              isOptional: true,
              onChanged: changed(SkillTextField.category),
            ),
            SkillLevelPicker(selected: draft.level),
            SkillYearsStepper(draft: draft),
            AppDateInput(
              label: l10n.fieldLastUsed,
              value: draft.lastUsed,
              today: today,
              latest: today,
              isOptional: true,
              onChanged: (date) =>
                  bloc.add(SkillFormLastUsedChangedEvent(date)),
            ),
            AppTextInput(
              key: const ValueKey(SkillTextField.notes),
              initialValue: draft.notes,
              label: l10n.fieldNotes,
              hint: l10n.skillsHintNotes,
              isOptional: true,
              isMultiline: true,
              onChanged: changed(SkillTextField.notes),
            ),
            TagEditor(
              tags: draft.tags,
              onAdded: (tag) => bloc.add(SkillFormTagAddedEvent(tag)),
              onRemoved: (tag) => bloc.add(SkillFormTagRemovedEvent(tag)),
            ),
            SkillLinkedCertificatesEditor(draft: draft),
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
