import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../domain/entities/certificate_draft.dart';
import 'form_field_label.dart';
import 'typed_text_direction.dart';

/// One text value of a certificate.
class CertificateTextInput extends StatefulWidget {
  const CertificateTextInput({
    super.key,
    required this.label,
    required this.onChanged,
    this.initialValue = '',
    this.hint,
    this.error,
    this.isOptional = false,
    this.isLeftToRight = false,
    this.isMultiline = false,
    this.isTitle = false,
    this.keyboardType,
  });

  final String label;
  final ValueChanged<String> onChanged;

  /// The text the input opens with; later changes of it are ignored.
  final String initialValue;
  final String? hint;
  final String? error;
  final bool isOptional;

  /// Codes and addresses; other text follows its own direction.
  final bool isLeftToRight;
  final bool isMultiline;

  /// Stops at the title limit and counts towards it.
  final bool isTitle;
  final TextInputType? keyboardType;

  @override
  State<CertificateTextInput> createState() => _CertificateTextInputState();
}

class _CertificateTextInputState extends State<CertificateTextInput> {
  static const _lines = 3;

  late final _controller = TextEditingController(text: widget.initialValue);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FormFieldLabel(
      label: widget.label,
      isOptional: widget.isOptional,
      child: ValueListenableBuilder<TextEditingValue>(
        valueListenable: _controller,
        builder: (context, value, _) => TextField(
          controller: _controller,
          onChanged: widget.onChanged,
          textDirection: widget.isLeftToRight
              ? TextDirection.ltr
              : typedTextDirection(value.text),
          keyboardType: widget.keyboardType,
          minLines: widget.isMultiline ? _lines : 1,
          maxLines: widget.isMultiline ? null : 1,
          textInputAction: widget.isMultiline ? null : TextInputAction.next,
          inputFormatters: [if (widget.isTitle) const _TitleLimit()],
          decoration: InputDecoration(
            hintText: widget.hint,
            hintMaxLines: _lines,
            errorText: widget.error,
            errorMaxLines: _lines,
            counterText: widget.isTitle
                ? '\u2066${value.text.runes.length} / '
                      '${CertificateDraft.maxTitleLength}\u2069'
                : null,
          ),
        ),
      ),
    );
  }
}

class _TitleLimit extends TextInputFormatter {
  const _TitleLimit();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final limited = CertificateDraft.limitTitle(newValue.text);
    if (limited == newValue.text) return newValue;
    return TextEditingValue(
      text: limited,
      selection: TextSelection.collapsed(offset: limited.length),
    );
  }
}
