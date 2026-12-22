import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../utils/typed_text_direction.dart';
import 'form_field_label.dart';

/// A labelled text input that follows typed text direction by default.
class AppTextInput extends StatefulWidget {
  const AppTextInput({
    super.key,
    required this.label,
    required this.onChanged,
    this.initialValue = '',
    this.hint,
    this.error,
    this.isOptional = false,
    this.isLeftToRight = false,
    this.isMultiline = false,
    this.maxLength,
    this.autofocus = false,
    this.keyboardType,
    this.isObscured = false,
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

  /// Stops at this many runes and shows a live `n / maxLength` counter.
  final int? maxLength;
  final bool autofocus;
  final TextInputType? keyboardType;

  /// Hides what is typed, for passwords; the keyboard learns nothing from it.
  final bool isObscured;

  @override
  State<AppTextInput> createState() => _AppTextInputState();
}

class _AppTextInputState extends State<AppTextInput> {
  static const _lines = 3;

  late final _controller = TextEditingController(text: widget.initialValue);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final maxLength = widget.maxLength;
    return FormFieldLabel(
      label: widget.label,
      isOptional: widget.isOptional,
      child: ValueListenableBuilder<TextEditingValue>(
        valueListenable: _controller,
        builder: (context, value, _) => TextField(
          controller: _controller,
          autofocus: widget.autofocus,
          onChanged: widget.onChanged,
          textDirection: widget.isLeftToRight
              ? TextDirection.ltr
              : typedTextDirection(value.text),
          keyboardType: widget.keyboardType,
          obscureText: widget.isObscured,
          enableSuggestions: !widget.isObscured,
          autocorrect: !widget.isObscured,
          minLines: widget.isMultiline ? _lines : 1,
          maxLines: widget.isMultiline ? null : 1,
          textInputAction: widget.isMultiline ? null : TextInputAction.next,
          inputFormatters: [if (maxLength != null) _RuneLengthLimit(maxLength)],
          decoration: InputDecoration(
            hintText: widget.hint,
            hintMaxLines: _lines,
            errorText: widget.error,
            errorMaxLines: _lines,
            counterText: maxLength == null
                ? null
                : '\u2066${value.text.runes.length} / $maxLength\u2069',
          ),
        ),
      ),
    );
  }
}

class _RuneLengthLimit extends TextInputFormatter {
  const _RuneLengthLimit(this.maxLength);

  final int maxLength;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.runes.length <= maxLength) return newValue;
    final limited = String.fromCharCodes(newValue.text.runes.take(maxLength));
    return TextEditingValue(
      text: limited,
      selection: TextSelection.collapsed(offset: limited.length),
    );
  }
}
