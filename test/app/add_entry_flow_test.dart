import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';

import '../support/app_harness.dart';
import '../support/fakes.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  Future<AppHarness> unlocked(WidgetTester tester) async {
    seedFinishedOwner(pin: '1234');
    final app = AppHarness(tester);
    await app.launch();
    await app.enterPin('1234');
    return app;
  }

  Finder sheetButton(String label) =>
      find.widgetWithText(OutlinedButton, label);

  testWidgets('the centre Add tab offers the five sections', (tester) async {
    final app = await unlocked(tester);

    await app.tapText(l10n.tabAdd);

    expect(find.text(l10n.addSheetTitle), findsOneWidget);
    expect(find.text(l10n.addSheetBody), findsOneWidget);
    for (final section in [
      l10n.certTitle,
      l10n.notesTitle,
      l10n.skillsTitle,
      l10n.goalsTitle,
      l10n.learningTitle,
    ]) {
      expect(sheetButton(section), findsOneWidget);
    }
  });

  testWidgets('choosing a section opens its new form', (tester) async {
    final app = await unlocked(tester);
    await app.tapText(l10n.tabAdd);

    await app.tap(sheetButton(l10n.notesTitle));

    expect(find.text(l10n.notesNewTitle), findsOneWidget);
    expect(find.text(l10n.addSheetTitle), findsNothing);
  });

  testWidgets('dismissing the sheet keeps the current tab', (tester) async {
    final app = await unlocked(tester);
    await app.tapText(l10n.tabAdd);

    await tester.tapAt(const Offset(4, 4));
    await tester.pumpAndSettle();

    expect(find.text(l10n.addSheetTitle), findsNothing);
    expect(find.text(l10n.tabHome), findsWidgets);
  });
}
