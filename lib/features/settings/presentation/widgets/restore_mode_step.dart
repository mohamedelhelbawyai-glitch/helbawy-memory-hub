import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/backup/domain/entities/backup_session.dart';
import '../../../../shared/backup/domain/entities/restore_mode.dart';
import '../../../../shared/widgets/option_row.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/theme_context.dart';

/// What the opened backup holds, and how to restore it.
class RestoreModeStep extends StatelessWidget {
  const RestoreModeStep({
    super.key,
    required this.session,
    required this.onChosen,
  });

  final BackupSession session;
  final ValueChanged<RestoreMode> onChosen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final entries = session.entryCounts.values.fold(0, (a, b) => a + b);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s16,
      children: [
        Text(
          '${l10n.restoreContents(entries)} '
          '${l10n.restoreAttachmentsLine(session.attachmentCount)}',
          style: context.typography.body,
        ),
        Text(l10n.restoreChoose, style: context.typography.title),
        _Choice(
          label: l10n.restoreReplace,
          help: l10n.restoreReplaceHelp,
          onTap: () => onChosen(const ReplaceAll()),
        ),
        _Choice(
          label: l10n.restoreMerge,
          help: l10n.restoreMergeHelp,
          onTap: () => onChosen(const MergeEntries()),
        ),
      ],
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({required this.label, required this.help, required this.onTap});

  final String label;
  final String help;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s4,
      children: [
        OptionRow(label: label, isSelected: false, onTap: onTap),
        Text(
          help,
          style: context.typography.bodySmall.copyWith(
            color: context.colors.mutedForeground,
          ),
        ),
      ],
    );
  }
}
