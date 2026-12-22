import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/backup/domain/entities/backup_summary.dart';
import '../../../../shared/entry_catalog/presentation/widgets/entry_type_label.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/theme_context.dart';

/// What a restore did.
class RestoreSummary extends StatelessWidget {
  const RestoreSummary({
    super.key,
    required this.summary,
    required this.onDone,
  });

  final BackupSummary summary;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s16,
      children: [
        Text(l10n.restoreDoneTitle, style: context.typography.title),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.s8,
            children: [
              for (final MapEntry(:key, :value) in summary.restored.entries)
                Text(l10n.restoreSummaryLine(entryTypeLabel(l10n, key), value)),
              Text(l10n.restoreAttachmentsLine(summary.attachments)),
              if (summary.skippedTotal > 0)
                Text(l10n.restoreSkippedLine(summary.skippedTotal)),
            ],
          ),
        ),
        FilledButton(onPressed: onDone, child: Text(l10n.restoreDone)),
      ],
    );
  }
}
