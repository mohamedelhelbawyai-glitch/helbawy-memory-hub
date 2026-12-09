import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../../../shared/widgets/dashed_border.dart';
import '../../../../shared/widgets/form_field_label.dart';
import '../../../../shared/widgets/inline_problem.dart';
import '../../../../utils/assets/app_assets_icons.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/theme_context.dart';
import '../../domain/entities/certificate_draft.dart';
import '../../domain/entities/certificate_file.dart';
import 'certificate_file_name.dart';
import 'certificate_file_tile.dart';

/// The file of the form: choose one, or see, replace and remove it.
class CertificateAttachmentPanel extends StatelessWidget {
  const CertificateAttachmentPanel({
    super.key,
    required this.attachment,
    required this.problem,
    required this.isAttaching,
    required this.isEnabled,
    required this.onChoose,
    required this.onRemove,
  });

  final DraftAttachment attachment;
  final String? problem;
  final bool isAttaching;
  final bool isEnabled;
  final VoidCallback onChoose;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final problem = this.problem;
    return FormFieldLabel(
      label: AppLocalizations.of(context).fieldFile,
      isOptional: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s8,
        children: [
          switch (attachment) {
            NoAttachment() => _ChooseFile(onTap: isEnabled ? onChoose : null),
            StoredAttachment(:final file) ||
            StagedFile(:final file) => _ChosenFile(
              file: file,
              onReplace: isEnabled ? onChoose : null,
              onRemove: isEnabled ? onRemove : null,
            ),
          },
          if (isAttaching) const LinearProgressIndicator(),
          if (problem != null) InlineProblem(problem),
        ],
      ),
    );
  }
}

class _ChooseFile extends StatelessWidget {
  const _ChooseFile({required this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DashedBorder(
      color: context.colors.borderStrong,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.mediumAll,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s16),
          child: Row(
            spacing: AppSpacing.s12,
            children: [
              const AppIcon(AppAssetsIcons.paperclip),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.fieldFile, style: context.typography.body),
                    Text(l10n.attachHelp, style: context.typography.caption),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChosenFile extends StatelessWidget {
  const _ChosenFile({
    required this.file,
    required this.onReplace,
    required this.onRemove,
  });

  final CertificateFile file;
  final VoidCallback? onReplace;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.colors;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s12,
        children: [
          Row(
            spacing: AppSpacing.s12,
            children: [
              CertificateFileTile(file),
              Expanded(child: CertificateFileName(file)),
            ],
          ),
          Wrap(
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s8,
            children: [
              OutlinedButton(
                onPressed: onReplace,
                child: Text(l10n.fileReplace),
              ),
              OutlinedButton(
                onPressed: onRemove,
                style: OutlinedButton.styleFrom(
                  foregroundColor: palette.destructive,
                  side: BorderSide(color: palette.destructive),
                ),
                child: Text(l10n.fileRemove),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
