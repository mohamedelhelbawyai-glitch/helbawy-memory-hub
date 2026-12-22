import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/theme_context.dart';
import '../../domain/entities/entry_group.dart';
import '../../domain/entities/entry_ref.dart';
import 'entry_row.dart';
import 'entry_type_label.dart';

/// Hits grouped by type: a header "Name · count", then the rows.
class GroupedEntryList extends StatelessWidget {
  const GroupedEntryList({
    super.key,
    required this.groups,
    required this.onOpen,
  });

  final List<EntryGroup> groups;
  final ValueChanged<EntryRef> onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s16,
      children: [
        for (final group in groups)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.s8,
            children: [
              Semantics(
                header: true,
                child: Text(
                  l10n.searchGroupHeader(
                    entryTypeLabel(l10n, group.type),
                    group.count,
                  ),
                  style: context.typography.caption.copyWith(
                    color: context.colors.mutedForeground,
                  ),
                ),
              ),
              for (final hit in group.hits)
                EntryRow(hit: hit, onTap: () => onOpen(hit.entry.ref)),
            ],
          ),
      ],
    );
  }
}
