import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/features/notes/presentation/widgets/note_markdown_view.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';
import 'package:my_hub/utils/style/theme/app_theme.dart';

void main() {
  Widget wrap(
    Widget child, {
    Locale locale = const Locale('en'),
    ThemeData? theme,
  }) {
    final base = theme ?? AppTheme.light;
    return MaterialApp(
      theme: base,
      locale: locale,
      builder: AppTheme.localized,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: SingleChildScrollView(child: child)),
    );
  }

  List<InlineSpan> allSpans(WidgetTester tester) {
    final spans = <InlineSpan>[];
    for (final richText in tester.widgetList<RichText>(find.byType(RichText))) {
      richText.text.visitChildren((span) {
        spans.add(span);
        return true;
      });
    }
    return spans;
  }

  testWidgets('omits empty or whitespace body cleanly', (tester) async {
    await tester.pumpWidget(wrap(const NoteMarkdownView(markdown: '   \n  ')));

    expect(find.byType(RichText), findsNothing);
  });

  testWidgets('renders headings, bold, italic, nested bold+italic, and lists', (
    tester,
  ) async {
    const md = '''
# Main heading
## Sub heading
### Small heading
Plain **bold** and *italic* and ***both***
- Bullet one
+ Bullet two
* Bullet three
1. First item
2. Second **item**
''';

    await tester.pumpWidget(wrap(const NoteMarkdownView(markdown: md)));

    expect(find.text('Main heading', findRichText: true), findsOneWidget);
    expect(find.text('Sub heading', findRichText: true), findsOneWidget);
    expect(find.text('Small heading', findRichText: true), findsOneWidget);
    expect(
      find.textContaining('Bullet one', findRichText: true),
      findsOneWidget,
    );
    expect(
      find.textContaining('Bullet two', findRichText: true),
      findsOneWidget,
    );
    expect(
      find.textContaining('Bullet three', findRichText: true),
      findsOneWidget,
    );
    expect(find.textContaining('1.'), findsOneWidget);
    expect(find.textContaining('2.'), findsOneWidget);

    final spans = allSpans(tester).whereType<TextSpan>().toList();
    expect(
      spans.any(
        (s) => s.text == 'bold' && s.style?.fontWeight == FontWeight.w600,
      ),
      isTrue,
    );
    expect(
      spans.any(
        (s) => s.text == 'italic' && s.style?.fontStyle == FontStyle.italic,
      ),
      isTrue,
    );
    expect(
      spans.any(
        (s) =>
            s.text == 'both' &&
            s.style?.fontWeight == FontWeight.w600 &&
            s.style?.fontStyle == FontStyle.italic,
      ),
      isTrue,
    );
  });

  testWidgets('renders unmatched markers and invalid links as plain text', (
    tester,
  ) async {
    const md = '**unclosed and *single and [bad](ftp://example.com)';
    await tester.pumpWidget(wrap(const NoteMarkdownView(markdown: md)));

    expect(
      find.text(
        '**unclosed and *single and [bad](ftp://example.com)',
        findRichText: true,
      ),
      findsOneWidget,
    );
  });

  testWidgets('renders clickable links in LTR and notifies on tap', (
    tester,
  ) async {
    Uri? tapped;
    await tester.pumpWidget(
      wrap(
        NoteMarkdownView(
          markdown: 'Visit [Docs](https://example.com/docs) today',
          onLinkTap: (uri) => tapped = uri,
        ),
      ),
    );

    final linkSpan = allSpans(tester)
        .whereType<TextSpan>()
        .firstWhere((s) => s.text == 'Docs');
    expect(linkSpan.style?.decoration, TextDecoration.underline);
    expect(linkSpan.recognizer, isA<TapGestureRecognizer>());

    (linkSpan.recognizer! as TapGestureRecognizer).onTap!();
    expect(tapped, Uri.parse('https://example.com/docs'));
  });

  testWidgets('displays raw URL links LTR in Arabic RTL context', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        const NoteMarkdownView(
          markdown: 'اقرأ [https://example.com/ar](https://example.com/ar)',
        ),
        locale: const Locale('ar'),
      ),
    );

    final span = allSpans(tester)
        .whereType<TextSpan>()
        .firstWhere((s) => (s.text ?? '').contains('https://example.com/ar'));
    // Directional isolate keeps URLs left-to-right inside RTL paragraphs.
    expect(span.text, contains('\u2066https://example.com/ar\u2069'));
  });

  testWidgets('disposes gesture recognizers on update and unmount', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        NoteMarkdownView(
          markdown: '[One](https://one.example.com)',
          onLinkTap: (_) {},
        ),
      ),
    );

    await tester.pumpWidget(
      wrap(
        NoteMarkdownView(
          markdown: '[Two](https://two.example.com)',
          onLinkTap: (_) {},
        ),
      ),
    );

    expect(find.textContaining('Two', findRichText: true), findsOneWidget);

    await tester.pumpWidget(wrap(const SizedBox.shrink()));
    expect(tester.takeException(), isNull);
  });

  for (final theme in [AppTheme.light, AppTheme.dark]) {
    for (final locale in [const Locale('en'), const Locale('ar')]) {
      testWidgets(
        'renders cleanly in ${theme.brightness.name} / ${locale.languageCode}',
        (tester) async {
          await tester.pumpWidget(
            wrap(
              const NoteMarkdownView(
                markdown: '# Title\n- **Bold** [Link](https://example.com)',
              ),
              locale: locale,
              theme: theme,
            ),
          );

          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
