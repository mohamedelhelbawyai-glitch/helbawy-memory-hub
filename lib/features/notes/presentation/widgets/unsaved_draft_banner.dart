import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/theme_context.dart';
import '../../domain/entities/note_draft.dart';

/// Offers the draft left behind when the app closed mid-note.
class UnsavedDraftBanner extends StatelessWidget {
  const UnsavedDraftBanner({
    super.key,
    required this.draft,
    required this.onContinue,
    required this.onDiscard,
  });

  final NoteDraft draft;
  final VoidCallback onContinue;
  final VoidCallback onDiscard;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.s8,
        children: [
          Text(
            AppLocalizations.of(context).noteDraftTitle,
            style: context.typography.title,
          ),
          Wrap(
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              FilledButton(
                onPressed: onContinue,
                child: Text(AppLocalizations.of(context).noteDraftContinue),
              ),
              TextButton(
                onPressed: onDiscard,
                child: Text(AppLocalizations.of(context).discard),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
