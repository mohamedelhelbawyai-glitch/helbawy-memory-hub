import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../utils/style/app_dimensions.dart';
import '../../utils/style/theme_context.dart';
import '../app_routes.dart';

/// Asks which section a new item belongs to, then opens that section's form.
Future<void> showAddEntrySheet(BuildContext context) async {
  final route = await showModalBottomSheet<String>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => const _AddEntrySheet(),
  );
  if (route != null && context.mounted) {
    context.push(route);
  }
}

class _AddEntrySheet extends StatelessWidget {
  const _AddEntrySheet();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final choices = [
      (label: l10n.certTitle, route: AppRoutes.certificateNew),
      (label: l10n.notesTitle, route: AppRoutes.noteNew),
      (label: l10n.skillsTitle, route: AppRoutes.skillNew),
      (label: l10n.goalsTitle, route: AppRoutes.goalNew),
      (label: l10n.learningTitle, route: AppRoutes.learningNew),
    ];
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.s16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s8,
          children: [
            Text(l10n.addSheetTitle, style: context.typography.title),
            Text(l10n.addSheetBody, style: context.typography.caption),
            for (final choice in choices)
              OutlinedButton(
                onPressed: () => Navigator.of(context).pop(choice.route),
                child: Text(choice.label),
              ),
          ],
        ),
      ),
    );
  }
}
