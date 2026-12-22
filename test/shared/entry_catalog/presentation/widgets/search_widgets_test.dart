import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/entry_group.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/entry_ref.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/entry_type.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/indexed_entry.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/match_range.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/search_hit.dart';
import 'package:my_hub/shared/entry_catalog/presentation/widgets/entry_row.dart';
import 'package:my_hub/shared/entry_catalog/presentation/widgets/entry_search_field.dart';
import 'package:my_hub/shared/entry_catalog/presentation/widgets/grouped_entry_list.dart';
import 'package:my_hub/shared/entry_catalog/presentation/widgets/highlighted_text.dart';

import '../../../../support/widget_host.dart';

SearchHit hit(
  EntryType type,
  int id,
  String title, {
  List<MatchRange> titleMatches = const [],
  String preview = '',
  List<String> tags = const [],
}) => SearchHit(
  entry: IndexedEntry(
    ref: EntryRef(type, id),
    title: title,
    preview: preview,
    tags: tags,
    isFavorite: false,
    createdAt: DateTime(2026),
    updatedAt: DateTime(2026),
  ),
  titleMatches: titleMatches,
  previewText: preview,
  previewMatches: const [],
);

List<InlineSpan> spansOf(WidgetTester tester) {
  final spans = <InlineSpan>[];
  tester.widget<RichText>(find.byType(RichText).first).text.visitChildren((
    span,
  ) {
    spans.add(span);
    return true;
  });
  return spans;
}

void main() {
  for (final language in ['en', 'ar']) {
    group('in $language', () {
      testWidgets('HighlightedText emphasizes only the matched spans', (
        tester,
      ) async {
        await pumpLocalized(
          tester,
          const HighlightedText('Reading list', matches: [MatchRange(0, 4)]),
          language: language,
        );

        final spans = spansOf(tester).whereType<TextSpan>().toList();
        final marked = spans.where(
          (span) => span.style?.backgroundColor != null,
        );
        expect(marked.map((span) => span.text), ['Read']);
        expect(spans.map((span) => span.text).join(), 'Reading list');
      });

      testWidgets('HighlightedText without matches is plain text', (
        tester,
      ) async {
        await pumpLocalized(
          tester,
          const HighlightedText('Plain', matches: []),
          language: language,
        );

        expect(find.text('Plain', findRichText: true), findsOneWidget);
        expect(
          spansOf(tester)
              .whereType<TextSpan>()
              .where((span) => span.style?.backgroundColor != null),
          isEmpty,
        );
      });

      testWidgets('EntryRow shows title, preview and tags and taps', (
        tester,
      ) async {
        var taps = 0;
        await pumpLocalized(
          tester,
          EntryRow(
            hit: hit(
              EntryType.note,
              1,
              'Weekend',
              preview: 'Plan the trip',
              tags: ['a', 'b', 'c', 'd'],
            ),
            onTap: () => taps++,
          ),
          language: language,
        );

        expect(find.text('Weekend', findRichText: true), findsOneWidget);
        expect(find.text('Plan the trip', findRichText: true), findsOneWidget);
        expect(find.text('+1'), findsOneWidget);
        await tester.tap(find.byType(EntryRow));
        expect(taps, 1);
      });

      testWidgets('GroupedEntryList shows "Name · count" headers', (
        tester,
      ) async {
        EntryRef? opened;
        await pumpLocalized(
          tester,
          GroupedEntryList(
            groups: [
              EntryGroup(
                type: EntryType.certificate,
                hits: [hit(EntryType.certificate, 1, 'Cloud')],
              ),
              EntryGroup(
                type: EntryType.note,
                hits: [
                  hit(EntryType.note, 2, 'One'),
                  hit(EntryType.note, 3, 'Two'),
                ],
              ),
            ],
            onOpen: (ref) => opened = ref,
          ),
          language: language,
        );

        final certificates = language == 'en' ? 'Certificates' : 'الشهادات';
        final notes = language == 'en' ? 'Notes' : 'الملاحظات';
        expect(find.text('$certificates · 1'), findsOneWidget);
        expect(find.text('$notes · 2'), findsOneWidget);
        await tester.tap(find.text('Two', findRichText: true));
        expect(opened, const EntryRef(EntryType.note, 3));
      });
    });
  }

  testWidgets('EntrySearchField reports typing and clears with its button', (
    tester,
  ) async {
    final typed = <String>[];
    var cleared = 0;
    await pumpLocalized(
      tester,
      EntrySearchField(onChanged: typed.add, onCleared: () => cleared++),
    );
    expect(find.byTooltip('Clear search'), findsNothing);

    await tester.enterText(find.byType(TextField), 'read');
    await tester.pump();
    expect(typed, ['read']);

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pump();

    expect(cleared, 1);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      '',
    );
  });
}
