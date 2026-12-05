import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/security/domain/entities/lock_after.dart';
import '../../../../shared/widgets/option_row.dart';
import '../../../../shared/widgets/preference_labels.dart';
import '../../../../utils/style/app_dimensions.dart';

class LockAfterDialog extends StatelessWidget {
  const LockAfterDialog({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final LockAfter selected;
  final ValueChanged<LockAfter> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.lockAfter),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s8,
        children: [
          for (final option in LockAfter.values)
            OptionRow(
              label: l10n.lockAfterName(option),
              isSelected: option == selected,
              onTap: () => onSelected(option),
            ),
          Text(l10n.lockAfterHelp),
        ],
      ),
    );
  }
}
