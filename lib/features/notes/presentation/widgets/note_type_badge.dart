import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_badge.dart';
import '../../domain/entities/note_type.dart';

/// The category of a note, as a label.
class NoteTypeBadge extends StatelessWidget {
  const NoteTypeBadge(this.type, {super.key});

  final NoteType type;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppBadge(switch (type) {
      NoteType.idea => l10n.noteTypeIdea,
      NoteType.work => l10n.noteTypeWork,
      NoteType.personal => l10n.noteTypePersonal,
    });
  }
}
