import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/form_field_label.dart';
import '../../domain/entities/note_type.dart';

/// Picks Idea, Work or Personal.
class NoteTypeSelector extends StatelessWidget {
  const NoteTypeSelector({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final NoteType selected;
  final ValueChanged<NoteType> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FormFieldLabel(
      label: l10n.fieldType,
      child: SizedBox(
        width: double.infinity,
        child: SegmentedButton<NoteType>(
          showSelectedIcon: false,
          segments: [
            for (final type in NoteType.values)
              ButtonSegment(value: type, label: Text(_labelOf(l10n, type))),
          ],
          selected: {selected},
          onSelectionChanged: (values) => onChanged(values.single),
        ),
      ),
    );
  }

  String _labelOf(AppLocalizations l10n, NoteType type) => switch (type) {
    NoteType.idea => l10n.noteTypeIdea,
    NoteType.work => l10n.noteTypeWork,
    NoteType.personal => l10n.noteTypePersonal,
  };
}
