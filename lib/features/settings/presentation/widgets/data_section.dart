import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import 'backup_row.dart';
import 'recently_deleted_row.dart';
import 'settings_card.dart';

/// "// your data": what happens to the owner's entries.
class DataSection extends StatelessWidget {
  const DataSection({super.key});

  @override
  Widget build(BuildContext context) {
    return SettingsCard(
      caption: AppLocalizations.of(context).secData,
      children: const [RecentlyDeletedRow(), Divider(), BackupRow()],
    );
  }
}
