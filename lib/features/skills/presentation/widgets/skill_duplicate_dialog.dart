import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../utils/style/app_dimensions.dart';

enum SkillDuplicateChoice { saveAnyway, openExisting }

/// Asks what to do when [name] is already used by another skill. Completes
/// with null when dismissed, which keeps the form unsaved.
Future<SkillDuplicateChoice?> askAboutDuplicate(
  BuildContext context,
  String name,
) => showDialog<SkillDuplicateChoice>(
  context: context,
  builder: (_) => _SkillDuplicateDialog(name: name),
);

class _SkillDuplicateDialog extends StatelessWidget {
  const _SkillDuplicateDialog({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    void choose(SkillDuplicateChoice choice) =>
        Navigator.of(context).pop(choice);
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.skillDuplicateTitle),
      content: Text(l10n.skillDuplicateBody(name)),
      actions: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s8,
          children: [
            FilledButton(
              onPressed: () => choose(SkillDuplicateChoice.saveAnyway),
              child: Text(l10n.skillSaveAnyway),
            ),
            OutlinedButton(
              onPressed: () => choose(SkillDuplicateChoice.openExisting),
              child: Text(l10n.skillOpenExisting),
            ),
          ],
        ),
      ],
    );
  }
}
