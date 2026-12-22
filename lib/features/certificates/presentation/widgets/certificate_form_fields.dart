import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_date_input.dart';
import '../../../../shared/widgets/app_text_input.dart';
import '../../../../shared/entry_catalog/presentation/widgets/suggesting_tag_editor.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../domain/entities/certificate_draft.dart';
import '../../domain/usecases/validate_certificate.dart';
import '../bloc/certificate_form_bloc.dart';
import 'attach_source_sheet.dart';
import 'certificate_attachment_panel.dart';
import 'certificate_form_messages.dart';

/// Every field of the form, in order.
class CertificateFormFields extends StatelessWidget {
  const CertificateFormFields({
    super.key,
    required this.state,
    required this.today,
    required this.fieldKeys,
  });

  static const _credentialHint = 'ABC-123';
  static const _linkHint = 'https://';

  final CertificateFormEditingState state;
  final DateTime today;

  /// Lets the page scroll to the first field in error.
  final Map<CertificateError, GlobalKey> fieldKeys;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<CertificateFormBloc>();
    final draft = state.draft;
    String? error(CertificateError error) =>
        state.errors.contains(error) ? l10n.certificateError(error) : null;
    ValueChanged<String> changed(CertificateTextField field) =>
        (value) => bloc.add(CertificateFormTextChangedEvent(field, value));
    final problem = state.attachProblem;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s16,
      children: [
        KeyedSubtree(
          key: fieldKeys[CertificateError.titleMissing],
          child: AppTextInput(
            key: const ValueKey(CertificateTextField.title),
            initialValue: draft.title,
            label: l10n.fieldTitle,
            hint: l10n.hintTitle,
            maxLength: CertificateDraft.maxTitleLength,
            error: error(CertificateError.titleMissing),
            onChanged: changed(CertificateTextField.title),
          ),
        ),
        KeyedSubtree(
          key: fieldKeys[CertificateError.issuerMissing],
          child: AppTextInput(
            key: const ValueKey(CertificateTextField.issuer),
            initialValue: draft.issuer,
            label: l10n.fieldIssuer,
            hint: l10n.hintIssuer,
            error: error(CertificateError.issuerMissing),
            onChanged: changed(CertificateTextField.issuer),
          ),
        ),
        KeyedSubtree(
          key: fieldKeys[CertificateError.issueDateMissing],
          child: AppDateInput(
            label: l10n.fieldIssueDate,
            value: draft.issueDate,
            today: today,
            error: error(CertificateError.issueDateMissing),
            onChanged: (date) =>
                bloc.add(CertificateFormIssueDateChangedEvent(date)),
          ),
        ),
        KeyedSubtree(
          key: fieldKeys[CertificateError.expiryBeforeIssue],
          child: AppDateInput(
            label: l10n.fieldExpiryDate,
            value: draft.expiryDate,
            today: today,
            isOptional: true,
            error: error(CertificateError.expiryBeforeIssue),
            onChanged: (date) =>
                bloc.add(CertificateFormExpiryDateChangedEvent(date)),
          ),
        ),
        AppTextInput(
          key: const ValueKey(CertificateTextField.credentialId),
          initialValue: draft.credentialId,
          label: l10n.fieldCredentialId,
          hint: _credentialHint,
          isOptional: true,
          isLeftToRight: true,
          onChanged: changed(CertificateTextField.credentialId),
        ),
        KeyedSubtree(
          key: fieldKeys[CertificateError.linkInvalid],
          child: AppTextInput(
            key: const ValueKey(CertificateTextField.verificationLink),
            initialValue: draft.verificationLink,
            label: l10n.fieldLink,
            hint: _linkHint,
            isOptional: true,
            isLeftToRight: true,
            keyboardType: TextInputType.url,
            error: error(CertificateError.linkInvalid),
            onChanged: changed(CertificateTextField.verificationLink),
          ),
        ),
        AppTextInput(
          key: const ValueKey(CertificateTextField.description),
          initialValue: draft.description,
          label: l10n.fieldDescription,
          hint: l10n.hintDescription,
          isOptional: true,
          isMultiline: true,
          onChanged: changed(CertificateTextField.description),
        ),
        SuggestingTagEditor(
          tags: draft.tags,
          onAdded: (tag) => bloc.add(CertificateFormTagAddedEvent(tag)),
          onRemoved: (tag) => bloc.add(CertificateFormTagRemovedEvent(tag)),
        ),
        CertificateAttachmentPanel(
          attachment: draft.attachment,
          problem: problem == null ? null : l10n.attachProblem(problem),
          isAttaching: state.isAttaching,
          isEnabled: !state.isBusy,
          onChoose: () => _chooseFile(context),
          onRemove: () => bloc.add(const CertificateFormFileRemovedEvent()),
        ),
      ],
    );
  }

  Future<void> _chooseFile(BuildContext context) async {
    FocusScope.of(context).unfocus();
    final bloc = context.read<CertificateFormBloc>();
    final source = await showAttachSourceSheet(context);
    if (source != null) bloc.add(CertificateFormAttachRequestedEvent(source));
  }
}
