import 'package:flutter/material.dart';

import '../../../../utils/style/theme_context.dart';
import '../../../utils/typed_text_direction.dart';
import '../../domain/entities/match_range.dart';

/// [text] with the spans in [matches] emphasized: bolder, on the theme's
/// selection color.
class HighlightedText extends StatelessWidget {
  const HighlightedText(
    this.text, {
    super.key,
    required this.matches,
    this.style,
    this.maxLines = 1,
  });

  final String text;
  final List<MatchRange> matches;
  final TextStyle? style;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final base = style ?? DefaultTextStyle.of(context).style;
    final emphasis = base.copyWith(
      fontWeight: FontWeight.w700,
      backgroundColor: context.colors.selection,
    );
    return Text.rich(
      TextSpan(style: base, children: _spans(emphasis)),
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
      textDirection: typedTextDirection(text),
    );
  }

  List<TextSpan> _spans(TextStyle emphasis) {
    final spans = <TextSpan>[];
    var from = 0;
    for (final match in matches) {
      final start = match.start.clamp(from, text.length);
      final end = match.end.clamp(start, text.length);
      if (start > from) spans.add(TextSpan(text: text.substring(from, start)));
      if (end > start) {
        spans.add(TextSpan(text: text.substring(start, end), style: emphasis));
      }
      from = end;
    }
    if (from < text.length) spans.add(TextSpan(text: text.substring(from)));
    return spans;
  }
}
