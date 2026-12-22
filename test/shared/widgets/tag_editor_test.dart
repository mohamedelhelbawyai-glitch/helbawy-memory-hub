import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/shared/widgets/tag_editor.dart';
import 'package:my_hub/shared/widgets/tag_pill.dart';

import '../../support/widget_host.dart';

void main() {
  late List<String> added;

  setUp(() => added = []);

  Future<void> pump(
    WidgetTester tester, {
    List<String> allTags = const [],
    List<String> tags = const [],
    String language = 'en',
  }) => pumpLocalized(
    tester,
    TagEditor(
      tags: tags,
      allTags: allTags,
      onAdded: added.add,
      onRemoved: (_) {},
    ),
    language: language,
  );

  for (final language in ['en', 'ar']) {
    testWidgets('suggests tags in use while typing ($language)', (
      tester,
    ) async {
      await pump(
        tester,
        allTags: ['work', 'workshop', 'books'],
        language: language,
      );
      expect(find.byType(ActionChip), findsNothing);

      await tester.enterText(find.byType(TextField), 'wo');
      await tester.pump();

      expect(find.widgetWithText(ActionChip, 'work'), findsOneWidget);
      expect(find.widgetWithText(ActionChip, 'workshop'), findsOneWidget);
      expect(find.widgetWithText(ActionChip, 'books'), findsNothing);
    });
  }

  testWidgets('tapping a suggestion adds it and clears the field', (
    tester,
  ) async {
    await pump(tester, allTags: ['work']);
    await tester.enterText(find.byType(TextField), 'wo');
    await tester.pump();

    await tester.tap(find.widgetWithText(ActionChip, 'work'));
    await tester.pump();

    expect(added, ['work']);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      '',
    );
    expect(find.byType(ActionChip), findsNothing);
  });

  testWidgets(
    'Enter on text matching a tag ignoring case reuses its spelling',
    (tester) async {
      await pump(tester, allTags: ['Work']);

      await tester.enterText(find.byType(TextField), 'work');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();

      expect(added, ['Work']);
    },
  );

  testWidgets('Enter on a new word creates a new tag', (tester) async {
    await pump(tester, allTags: ['work']);

    await tester.enterText(find.byType(TextField), 'garden');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();

    expect(added, ['garden']);
  });

  testWidgets('tags already on the entry are not suggested again', (
    tester,
  ) async {
    await pump(tester, allTags: ['work', 'books'], tags: ['work']);

    await tester.enterText(find.byType(TextField), 'o');
    await tester.pump();

    expect(find.widgetWithText(ActionChip, 'work'), findsNothing);
    expect(find.widgetWithText(ActionChip, 'books'), findsOneWidget);
  });

  testWidgets('without suggestions it behaves as before', (tester) async {
    await pump(tester);

    await tester.enterText(find.byType(TextField), 'new');
    await tester.tap(find.byType(OutlinedButton));
    await tester.pump();

    expect(added, ['new']);
  });

  group('TagPill', () {
    testWidgets('is plain text when it has no onTap', (tester) async {
      await pumpLocalized(tester, const TagPill('work'));

      expect(find.byType(InkWell), findsNothing);
    });

    testWidgets('calls onTap and says what it opens', (tester) async {
      var taps = 0;
      await pumpLocalized(tester, TagPill('work', onTap: () => taps++));

      await tester.tap(find.text('work'));

      expect(taps, 1);
      expect(
        find.bySemanticsLabel('Show everything tagged work'),
        findsOneWidget,
      );
    });
  });
}
