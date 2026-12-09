import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/utils/typed_text_direction.dart';
import '../../../../shared/widgets/form_field_label.dart';
import '../../../../utils/style/app_dimensions.dart';

/// The multi-line body of a note. The controller belongs to the form, which
/// moves the selection after a formatting action.
class NoteBodyField extends StatelessWidget {
  const NoteBodyField({
    super.key,
    required this.controller,
    required this.onChanged,
    this.autofocus = false,
  });

  final TextEditingController controller;
  final bool autofocus;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FormFieldLabel(
      label: l10n.fieldBody,
      child: ValueListenableBuilder<TextEditingValue>(
        valueListenable: controller,
        builder: (context, value, _) => ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSizes.notePreviewMinHeight,
          ),
          child: TextField(
            controller: controller,
            autofocus: autofocus,
            onChanged: onChanged,
            textDirection: typedTextDirection(value.text),
            keyboardType: TextInputType.multiline,
            minLines: 6,
            maxLines: null,
            decoration: InputDecoration(hintText: l10n.notesHintBody),
          ),
        ),
      ),
    );
  }
}
