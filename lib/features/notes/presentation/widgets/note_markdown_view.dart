import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/app_typography.dart';
import '../../../../utils/style/theme_context.dart';
import '../../domain/entities/note_markdown.dart';

/// A note body drawn from its Markdown, with tappable links.
class NoteMarkdownView extends StatefulWidget {
  const NoteMarkdownView({super.key, required this.markdown, this.onLinkTap});

  final String markdown;
  final void Function(Uri uri)? onLinkTap;

  @override
  State<NoteMarkdownView> createState() => _NoteMarkdownViewState();
}

class _NoteMarkdownViewState extends State<NoteMarkdownView> {
  final List<TapGestureRecognizer> _recognizers = [];

  @override
  Widget build(BuildContext context) {
    if (_recognizers.isNotEmpty) {
      for (final recognizer in _recognizers) {
        recognizer.dispose();
      }
      _recognizers.clear();
    }

    final trimmed = widget.markdown.trim();
    if (trimmed.isEmpty) {
      return const SizedBox.shrink();
    }

    final blocks = NoteMarkdown.parse(widget.markdown);
    final typography = context.typography;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.s8,
      children: [for (final block in blocks) _buildBlock(block, typography)],
    );
  }

  Widget _buildBlock(NoteBlock block, AppTypography typography) {
    final base = typography.reading;
    switch (block) {
      case NoteHeadingBlock(:final level, :final spans):
        final headingStyle = switch (level) {
          1 => typography.h2,
          2 => typography.h3,
          3 => typography.h4,
          _ => base,
        };
        return Text.rich(
          TextSpan(
            style: headingStyle,
            children: _spansOf(spans, headingStyle),
          ),
        );

      case NoteParagraphBlock(:final spans):
        return Text.rich(
          TextSpan(style: base, children: _spansOf(spans, base)),
        );

      case NoteBulletItemBlock(:final spans):
        final bulletStyle = typography.reading;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.s8,
          children: [
            Text('•', style: bulletStyle),
            Expanded(
              child: Text.rich(
                TextSpan(
                  style: bulletStyle,
                  children: _spansOf(spans, bulletStyle),
                ),
              ),
            ),
          ],
        );

      case NoteNumberedItemBlock(:final number, :final spans):
        final numberedStyle = typography.reading;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.s8,
          children: [
            Text("$number.", style: numberedStyle),
            Expanded(
              child: Text.rich(
                TextSpan(
                  style: numberedStyle,
                  children: _spansOf(spans, numberedStyle),
                ),
              ),
            ),
          ],
        );
    }
  }

  List<InlineSpan> _spansOf(List<NoteInlineSpan> spans, TextStyle style) {
    final result = <InlineSpan>[];
    for (final span in spans) {
      switch (span) {
        case NotePlainSpan(:final text):
          result.add(TextSpan(text: text, style: style));
        case NoteBoldSpan(:final children):
          result.addAll(
            _spansOf(children, style.copyWith(fontWeight: FontWeight.w600)),
          );
        case NoteItalicSpan(:final children):
          result.addAll(
            _spansOf(children, style.copyWith(fontStyle: FontStyle.italic)),
          );
        case NoteLinkSpan(:final label, :final url):
          final recognizer = TapGestureRecognizer()
            ..onTap = () => widget.onLinkTap?.call(Uri.parse(url));
          _recognizers.add(recognizer);
          result.add(
            TextSpan(
              text: _linkLabel(label),
              style: style.copyWith(decoration: TextDecoration.underline),
              recognizer: recognizer,
            ),
          );
      }
    }
    return result;
  }

  static final _httpPrefix = RegExp('^https?://', caseSensitive: false);

  String _linkLabel(String label) {
    if (_httpPrefix.hasMatch(label)) {
      return '\u2066$label\u2069';
    }
    return label;
  }

  @override
  void dispose() {
    for (final recognizer in _recognizers) {
      recognizer.dispose();
    }
    super.dispose();
  }
}
