/// The 6 formatting actions available on the note editor toolbar.
enum NoteFormatAction { heading, bold, italic, bulletList, numberedList, link }

/// Updated body text and selection range returned by a toolbar transform.
final class NoteTextEdit {
  const NoteTextEdit({
    required this.text,
    required this.selectionStart,
    required this.selectionEnd,
  });

  final String text;
  final int selectionStart;
  final int selectionEnd;
}

sealed class NoteBlock {
  const NoteBlock();
}

final class NoteHeadingBlock extends NoteBlock {
  const NoteHeadingBlock({required this.level, required this.spans});

  final int level;
  final List<NoteInlineSpan> spans;

  @override
  bool operator ==(Object other) =>
      other is NoteHeadingBlock &&
      other.level == level &&
      _spansEqual(other.spans, spans);

  @override
  int get hashCode => Object.hash(level, Object.hashAll(spans));
}

final class NoteParagraphBlock extends NoteBlock {
  const NoteParagraphBlock(this.spans);

  final List<NoteInlineSpan> spans;

  @override
  bool operator ==(Object other) =>
      other is NoteParagraphBlock && _spansEqual(other.spans, spans);

  @override
  int get hashCode => Object.hashAll(spans);
}

final class NoteBulletItemBlock extends NoteBlock {
  const NoteBulletItemBlock(this.spans);

  final List<NoteInlineSpan> spans;

  @override
  bool operator ==(Object other) =>
      other is NoteBulletItemBlock && _spansEqual(other.spans, spans);

  @override
  int get hashCode => Object.hashAll(spans);
}

final class NoteNumberedItemBlock extends NoteBlock {
  const NoteNumberedItemBlock({required this.number, required this.spans});

  final int number;
  final List<NoteInlineSpan> spans;

  @override
  bool operator ==(Object other) =>
      other is NoteNumberedItemBlock &&
      other.number == number &&
      _spansEqual(other.spans, spans);

  @override
  int get hashCode => Object.hash(number, Object.hashAll(spans));
}

sealed class NoteInlineSpan {
  const NoteInlineSpan();
}

final class NotePlainSpan extends NoteInlineSpan {
  const NotePlainSpan(this.text);

  final String text;

  @override
  bool operator ==(Object other) =>
      other is NotePlainSpan && other.text == text;

  @override
  int get hashCode => text.hashCode;
}

final class NoteBoldSpan extends NoteInlineSpan {
  const NoteBoldSpan(this.children);

  final List<NoteInlineSpan> children;

  @override
  bool operator ==(Object other) =>
      other is NoteBoldSpan && _spansEqual(other.children, children);

  @override
  int get hashCode => Object.hashAll(children);
}

final class NoteItalicSpan extends NoteInlineSpan {
  const NoteItalicSpan(this.children);

  final List<NoteInlineSpan> children;

  @override
  bool operator ==(Object other) =>
      other is NoteItalicSpan && _spansEqual(other.children, children);

  @override
  int get hashCode => Object.hashAll(children);
}

final class NoteLinkSpan extends NoteInlineSpan {
  const NoteLinkSpan({required this.label, required this.url});

  final String label;
  final String url;

  @override
  bool operator ==(Object other) =>
      other is NoteLinkSpan && other.label == label && other.url == url;

  @override
  int get hashCode => Object.hash(label, url);
}

bool _spansEqual(List<NoteInlineSpan> a, List<NoteInlineSpan> b) =>
    a.length == b.length && a.indexed.every((entry) => b[entry.$1] == entry.$2);

/// Pure-Dart Markdown parser, plain-text extractor, and toolbar transforms
/// for the 6 supported constructs: headings, bold, italic, bulleted lists,
/// numbered lists, and HTTP(S) links.
abstract final class NoteMarkdown {
  static const maxAutoTitleLength = 60;

  static final _headingPattern = RegExp(r'^(#{1,3})\s+(.*)$');
  static final _bulletPattern = RegExp(r'^[-*+]\s+(.*)$');
  static final _numberedPattern = RegExp(r'^(\d+)\.\s+(.*)$');
  static final _linkSchemePattern = RegExp('^https?://', caseSensitive: false);

  static bool isValidLink(String raw) {
    final link = raw.trim();
    if (link.isEmpty || link.contains(RegExp(r'\s'))) return false;
    if (!link.startsWith(_linkSchemePattern)) return false;
    return Uri.tryParse(link)?.host.contains('.') ?? false;
  }

  static List<NoteBlock> parse(String markdown) {
    final normalized = markdown.replaceAll('\r\n', '\n');
    final lines = normalized.split('\n');
    final blocks = <NoteBlock>[];
    final paragraphLines = <String>[];

    void flushParagraph() {
      if (paragraphLines.isEmpty) return;
      blocks.add(NoteParagraphBlock(_parseInline(paragraphLines.join('\n'))));
      paragraphLines.clear();
    }

    for (final line in lines) {
      if (line.trim().isEmpty) {
        flushParagraph();
        continue;
      }
      if (_headingPattern.firstMatch(line) case final match?) {
        flushParagraph();
        blocks.add(
          NoteHeadingBlock(
            level: match.group(1)!.length,
            spans: _parseInline(match.group(2)!),
          ),
        );
      } else if (_bulletPattern.firstMatch(line) case final match?) {
        flushParagraph();
        blocks.add(NoteBulletItemBlock(_parseInline(match.group(1)!)));
      } else if (_numberedPattern.firstMatch(line) case final match?) {
        flushParagraph();
        blocks.add(
          NoteNumberedItemBlock(
            number: int.parse(match.group(1)!),
            spans: _parseInline(match.group(2)!),
          ),
        );
      } else {
        paragraphLines.add(line);
      }
    }
    flushParagraph();
    return blocks;
  }

  /// Plain-text body preview with Markdown syntax stripped, or `''` when empty.
  static String plainTextPreview(String body) {
    if (body.trim().isEmpty) return '';
    final blocks = parse(body);
    final lines = <String>[];
    for (final block in blocks) {
      final text = switch (block) {
        NoteHeadingBlock(:final spans) => _plainTextOfSpans(spans),
        NoteParagraphBlock(:final spans) => _plainTextOfSpans(spans),
        NoteBulletItemBlock(:final spans) => _plainTextOfSpans(spans),
        NoteNumberedItemBlock(:final spans) => _plainTextOfSpans(spans),
      }.trim();
      if (text.isNotEmpty) lines.add(text);
    }
    return lines.join('\n');
  }

  /// First non-whitespace body line stripped of Markdown markers, capped at
  /// [maxAutoTitleLength] runes without appending `...`.
  static String autoTitleOf(String body) {
    final lines = body.replaceAll('\r\n', '\n').split('\n');
    for (final raw in lines) {
      final line = raw.trim();
      if (line.isEmpty) continue;
      final strippedPrefix = _stripLinePrefix(line);
      final plain = _plainTextOfSpans(_parseInline(strippedPrefix)).trim();
      final candidate = plain.isEmpty ? strippedPrefix.trim() : plain;
      if (candidate.isEmpty) continue;
      return candidate.runes.length <= maxAutoTitleLength
          ? candidate
          : String.fromCharCodes(candidate.runes.take(maxAutoTitleLength));
    }
    return '';
  }

  static String _stripLinePrefix(String line) {
    if (_headingPattern.firstMatch(line) case final m?) return m.group(2)!;
    if (_bulletPattern.firstMatch(line) case final m?) return m.group(1)!;
    if (_numberedPattern.firstMatch(line) case final m?) return m.group(2)!;
    return line;
  }

  static String _plainTextOfSpans(List<NoteInlineSpan> spans) {
    final buffer = StringBuffer();
    for (final span in spans) {
      switch (span) {
        case NotePlainSpan(:final text):
          buffer.write(text);
        case NoteBoldSpan(:final children):
          buffer.write(_plainTextOfSpans(children));
        case NoteItalicSpan(:final children):
          buffer.write(_plainTextOfSpans(children));
        case NoteLinkSpan(:final label):
          buffer.write(label);
      }
    }
    return buffer.toString();
  }

  static List<NoteInlineSpan> _parseInline(String text) {
    final spans = <NoteInlineSpan>[];
    final plain = StringBuffer();
    var i = 0;

    void flushPlain() {
      if (plain.isEmpty) return;
      final value = plain.toString();
      if (spans.isNotEmpty && spans.last is NotePlainSpan) {
        final previous = spans.removeLast() as NotePlainSpan;
        spans.add(NotePlainSpan('${previous.text}$value'));
      } else {
        spans.add(NotePlainSpan(value));
      }
      plain.clear();
    }

    while (i < text.length) {
      if (text[i] == '[') {
        final link = _tryParseLink(text, i);
        if (link != null) {
          flushPlain();
          spans.add(link.$1);
          i = link.$2;
          continue;
        }
      }

      if (text.startsWith('***', i)) {
        final end = _findClosingTripleStar(text, i + 3);
        if (end != -1 && end > i + 3) {
          flushPlain();
          spans.add(
            NoteBoldSpan([
              NoteItalicSpan(_parseInline(text.substring(i + 3, end))),
            ]),
          );
          i = end + 3;
          continue;
        }
      }

      if (text.startsWith('**', i)) {
        final end = _findClosingDoubleStar(text, i + 2);
        if (end != -1 && end > i + 2) {
          flushPlain();
          spans.add(NoteBoldSpan(_parseInline(text.substring(i + 2, end))));
          i = end + 2;
          continue;
        }
        plain.write('**');
        i += 2;
        continue;
      }

      if (text[i] == '*') {
        final end = _findClosingSingleStar(text, i + 1);
        if (end != -1 && end > i + 1) {
          flushPlain();
          spans.add(NoteItalicSpan(_parseInline(text.substring(i + 1, end))));
          i = end + 1;
          continue;
        }
      }

      plain.write(text[i]);
      i++;
    }

    flushPlain();
    return spans;
  }

  static (NoteLinkSpan, int)? _tryParseLink(String text, int start) {
    final closeBracket = text.indexOf(']', start + 1);
    if (closeBracket == -1 ||
        closeBracket + 1 >= text.length ||
        text[closeBracket + 1] != '(') {
      return null;
    }
    final closeParen = text.indexOf(')', closeBracket + 2);
    if (closeParen == -1) return null;
    final label = text.substring(start + 1, closeBracket);
    final url = text.substring(closeBracket + 2, closeParen).trim();
    if (label.contains('\n') || !isValidLink(url)) return null;
    return (
      NoteLinkSpan(label: label.isEmpty ? url : label, url: url),
      closeParen + 1,
    );
  }

  static int _findClosingTripleStar(String text, int from) {
    final index = text.indexOf('***', from);
    if (index == -1) return -1;
    final newline = text.indexOf('\n', from);
    if (newline != -1 && newline < index) return -1;
    return index;
  }

  static int _findClosingDoubleStar(String text, int from) {
    var cursor = from;
    while (cursor < text.length) {
      final index = text.indexOf('**', cursor);
      if (index == -1) return -1;
      final newline = text.indexOf('\n', from);
      if (newline != -1 && newline < index) return -1;
      // Handle `**bold *italic***` where closing `*` precedes `**`.
      if (index + 2 < text.length &&
          text[index + 2] == '*' &&
          _hasOddSingleStars(text.substring(from, index))) {
        return index + 1;
      }
      return index;
    }
    return -1;
  }

  static bool _hasOddSingleStars(String slice) {
    var count = 0;
    var i = 0;
    while (i < slice.length) {
      if (slice.startsWith('**', i)) {
        i += 2;
      } else if (slice[i] == '*') {
        count++;
        i++;
      } else {
        i++;
      }
    }
    return count.isOdd;
  }

  static int _findClosingSingleStar(String text, int from) {
    var i = from;
    while (i < text.length) {
      if (text[i] == '\n') return -1;
      if (text.startsWith('**', i)) {
        final closeBold = _findClosingDoubleStar(text, i + 2);
        if (closeBold != -1) {
          i = closeBold + 2;
          continue;
        }
        i += 2;
        continue;
      }
      if (text[i] == '*') return i;
      i++;
    }
    return -1;
  }

  /// Applies one of the 5 direct formatting toolbar actions (`link` uses
  /// [insertLink]) and returns the updated text and selection range.
  static NoteTextEdit applyFormat({
    required String text,
    required int selectionStart,
    required int selectionEnd,
    required NoteFormatAction action,
  }) {
    final (start, end) = _clampRange(text.length, selectionStart, selectionEnd);
    return switch (action) {
      NoteFormatAction.heading => _toggleLinePrefix(
        text: text,
        start: start,
        end: end,
        matchPrefix: RegExp(r'^#{1,3} '),
        addPrefix: (_) => '# ',
      ),
      NoteFormatAction.bulletList => _toggleLinePrefix(
        text: text,
        start: start,
        end: end,
        matchPrefix: RegExp(r'^[-*+] '),
        addPrefix: (_) => '- ',
      ),
      NoteFormatAction.numberedList => _toggleLinePrefix(
        text: text,
        start: start,
        end: end,
        matchPrefix: RegExp(r'^\d+\. '),
        addPrefix: (index) => '${index + 1}. ',
      ),
      NoteFormatAction.bold => _toggleInlineMarker(
        text: text,
        start: start,
        end: end,
        marker: '**',
      ),
      NoteFormatAction.italic => _toggleInlineMarker(
        text: text,
        start: start,
        end: end,
        marker: '*',
      ),
      NoteFormatAction.link => NoteTextEdit(
        text: text,
        selectionStart: start,
        selectionEnd: end,
      ),
    };
  }

  static NoteTextEdit insertLink({
    required String text,
    required int selectionStart,
    required int selectionEnd,
    required String url,
    String? label,
  }) {
    final (start, end) = _clampRange(text.length, selectionStart, selectionEnd);
    final selected = text.substring(start, end);
    final cleanUrl = url.trim();
    final trimmedLabel = label?.trim() ?? '';
    final resolvedLabel = trimmedLabel.isNotEmpty
        ? trimmedLabel
        : (selected.trim().isNotEmpty ? selected.trim() : cleanUrl);
    final inserted = '[$resolvedLabel]($cleanUrl)';
    final updated = text.replaceRange(start, end, inserted);
    final cursor = start + inserted.length;
    return NoteTextEdit(
      text: updated,
      selectionStart: cursor,
      selectionEnd: cursor,
    );
  }

  static (int, int) _clampRange(int length, int start, int end) {
    final a = start.clamp(0, length);
    final b = end.clamp(0, length);
    return a <= b ? (a, b) : (b, a);
  }

  static NoteTextEdit _toggleLinePrefix({
    required String text,
    required int start,
    required int end,
    required RegExp matchPrefix,
    required String Function(int lineIndex) addPrefix,
  }) {
    final blockStart = start == 0 ? 0 : text.lastIndexOf('\n', start - 1) + 1;
    final rawBlockEnd = text.indexOf('\n', end);
    final blockEnd = rawBlockEnd == -1 ? text.length : rawBlockEnd;
    final lines = text.substring(blockStart, blockEnd).split('\n');
    final allPrefixed = lines.every(matchPrefix.hasMatch);

    var newStart = start;
    var newEnd = end;
    var offset = blockStart;
    final updatedLines = <String>[];

    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      final String nextLine;
      final int delta;
      if (allPrefixed) {
        final match = matchPrefix.firstMatch(line)!;
        nextLine = line.substring(match.end);
        delta = -match.end;
      } else if (matchPrefix.hasMatch(line)) {
        nextLine = line;
        delta = 0;
      } else {
        final prefix = addPrefix(i);
        nextLine = '$prefix$line';
        delta = prefix.length;
      }
      if (offset <= start) newStart += delta;
      if (offset <= end) newEnd += delta;
      offset += line.length + 1;
      updatedLines.add(nextLine);
    }

    final updated = text.replaceRange(
      blockStart,
      blockEnd,
      updatedLines.join('\n'),
    );
    return NoteTextEdit(
      text: updated,
      selectionStart: newStart.clamp(blockStart, updated.length),
      selectionEnd: newEnd.clamp(blockStart, updated.length),
    );
  }

  static NoteTextEdit _toggleInlineMarker({
    required String text,
    required int start,
    required int end,
    required String marker,
  }) {
    final len = marker.length;
    if (start < end) {
      final selected = text.substring(start, end);
      if (selected.startsWith(marker) &&
          selected.endsWith(marker) &&
          selected.length >= len * 2 &&
          !_isDoubleStarMistakenForSingle(selected, marker)) {
        final inner = selected.substring(len, selected.length - len);
        return NoteTextEdit(
          text: text.replaceRange(start, end, inner),
          selectionStart: start,
          selectionEnd: end - len * 2,
        );
      }
      if (start >= len &&
          end + len <= text.length &&
          text.substring(start - len, start) == marker &&
          text.substring(end, end + len) == marker &&
          !_hasOuterExtraStar(text, start, end, marker)) {
        final unwrapped = text.replaceRange(start - len, end + len, selected);
        return NoteTextEdit(
          text: unwrapped,
          selectionStart: start - len,
          selectionEnd: end - len,
        );
      }
      final wrapped = text.replaceRange(start, end, '$marker$selected$marker');
      return NoteTextEdit(
        text: wrapped,
        selectionStart: start + len,
        selectionEnd: end + len,
      );
    }

    if (start >= len &&
        start + len <= text.length &&
        text.substring(start - len, start) == marker &&
        text.substring(start, start + len) == marker &&
        !_hasOuterExtraStar(text, start, start, marker)) {
      return NoteTextEdit(
        text: text.replaceRange(start - len, start + len, ''),
        selectionStart: start - len,
        selectionEnd: start - len,
      );
    }
    return NoteTextEdit(
      text: text.replaceRange(start, start, '$marker$marker'),
      selectionStart: start + len,
      selectionEnd: start + len,
    );
  }

  static bool _isDoubleStarMistakenForSingle(String selected, String marker) =>
      marker == '*' && selected.startsWith('**') && selected.endsWith('**');

  static bool _hasOuterExtraStar(
    String text,
    int start,
    int end,
    String marker,
  ) {
    if (marker != '*') return false;
    final leftExtra = start >= 2 && text[start - 2] == '*';
    final rightExtra = end + 1 < text.length && text[end + 1] == '*';
    return leftExtra && rightExtra;
  }
}
