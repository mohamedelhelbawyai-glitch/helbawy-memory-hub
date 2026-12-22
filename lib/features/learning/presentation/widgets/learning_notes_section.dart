import 'package:flutter/material.dart';

import '../../../../core/result.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/utils/typed_text_direction.dart';
import '../../../../shared/widgets/labelled_section.dart';
import '../../../../shared/widgets/storage_full_banner.dart';
import '../../../../utils/style/app_dimensions.dart';

/// Editable learning notes on the topic detail screen. Syncs the controller
/// only when [syncVersion] changes so active typing never loses cursor position.
class LearningNotesSection extends StatefulWidget {
  const LearningNotesSection({
    super.key,
    required this.notesDraft,
    required this.syncVersion,
    required this.hasUnsavedNotes,
    required this.isSaving,
    required this.saveFailure,
    required this.onChanged,
    required this.onSave,
  });

  final String notesDraft;
  final int syncVersion;
  final bool hasUnsavedNotes;
  final bool isSaving;
  final FailureKind? saveFailure;
  final ValueChanged<String> onChanged;
  final VoidCallback onSave;

  @override
  State<LearningNotesSection> createState() => _LearningNotesSectionState();
}

class _LearningNotesSectionState extends State<LearningNotesSection> {
  static const _minLines = 3;

  late final TextEditingController _controller = TextEditingController(
    text: widget.notesDraft,
  );

  @override
  void didUpdateWidget(LearningNotesSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.syncVersion != oldWidget.syncVersion &&
        _controller.text != widget.notesDraft) {
      _controller.value = TextEditingValue(
        text: widget.notesDraft,
        selection: TextSelection.collapsed(offset: widget.notesDraft.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return LabelledSection(
      label: l10n.fieldLearningNotes,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s12,
        children: [
          if (widget.saveFailure == FailureKind.storageFull)
            StorageFullBanner(onRetry: widget.onSave),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: _controller,
            builder: (context, value, _) => TextField(
              controller: _controller,
              enabled: !widget.isSaving,
              onChanged: widget.onChanged,
              minLines: _minLines,
              maxLines: null,
              textDirection: typedTextDirection(value.text),
              decoration: InputDecoration(
                hintText: l10n.learningHintNotes,
                hintMaxLines: _minLines,
              ),
            ),
          ),
          FilledButton(
            onPressed: widget.hasUnsavedNotes && !widget.isSaving
                ? widget.onSave
                : null,
            child: Text(l10n.learningSaveNotes),
          ),
        ],
      ),
    );
  }
}
