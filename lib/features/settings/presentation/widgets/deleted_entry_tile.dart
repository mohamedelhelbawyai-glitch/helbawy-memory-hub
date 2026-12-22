import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/entry_catalog/presentation/widgets/entry_type_label.dart';
import '../../../../shared/recycle_bin/domain/entities/deleted_entry.dart';
import '../../../../shared/utils/typed_text_direction.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/theme_context.dart';

/// One deleted entry: title, type and days left, with Restore and Delete
/// permanently.
class DeletedEntryTile extends StatelessWidget {
  const DeletedEntryTile({
    super.key,
    required this.entry,
    required this.daysLeft,
    required this.onRestore,
    required this.onDeletePermanently,
  });

  final DeletedEntry entry;
  final int daysLeft;
  final VoidCallback onRestore;
  final VoidCallback onDeletePermanently;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.colors;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.s8,
        children: [
          Text(
            entry.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textDirection: typedTextDirection(entry.title),
            style: context.typography.title,
          ),
          Text(
            '${entryTypeName(l10n, entry.ref.type)} · '
            '${l10n.deletedDaysLeft(daysLeft)}',
            style: context.typography.caption.copyWith(
              color: palette.mutedForeground,
            ),
          ),
          Wrap(
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s8,
            children: [
              OutlinedButton(
                onPressed: onRestore,
                child: Text(l10n.restoreAction),
              ),
              OutlinedButton(
                onPressed: onDeletePermanently,
                style: OutlinedButton.styleFrom(
                  foregroundColor: palette.destructive,
                  side: BorderSide(color: palette.destructiveBorder),
                ),
                child: Text(l10n.purgeAction),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
