import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_text_input.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../domain/usecases/validate_note_link.dart';

/// A link to put in a note: its address and an optional text.
typedef NoteLinkEntry = ({String url, String label});

/// Asks for a link; completes with null when the owner cancels.
Future<NoteLinkEntry?> showNoteLinkDialog(BuildContext context) =>
    showDialog<NoteLinkEntry>(
      context: context,
      builder: (_) => const _NoteLinkDialog(),
    );

class _NoteLinkDialog extends StatefulWidget {
  const _NoteLinkDialog();

  @override
  State<_NoteLinkDialog> createState() => _NoteLinkDialogState();
}

class _NoteLinkDialogState extends State<_NoteLinkDialog> {
  static const _validate = ValidateNoteLink();

  String _url = '';
  String _label = '';
  bool _showError = false;

  void _insert() {
    final url = _url.trim();
    if (!_validate(url)) {
      setState(() => _showError = true);
      return;
    }
    Navigator.of(context).pop((url: url, label: _label.trim()));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.noteLinkDialogTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s16,
        children: [
          AppTextInput(
            label: l10n.noteLinkUrlLabel,
            autofocus: true,
            isLeftToRight: true,
            keyboardType: TextInputType.url,
            error: _showError ? l10n.badLink : null,
            onChanged: (value) => _url = value,
          ),
          AppTextInput(
            label: l10n.noteLinkTextLabel,
            isOptional: true,
            onChanged: (value) => _label = value,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(onPressed: _insert, child: Text(l10n.noteLinkInsert)),
      ],
    );
  }
}
