import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';
import 'package:my_hub/navigation/app_routes.dart';
import 'package:my_hub/shared/widgets/layout/app_navigation_bar.dart';

import '../../../support/app_harness.dart';
import '../../../support/fakes.dart';
import '../../../support/learning_fakes.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));
  final deleteButton = find.byTooltip(l10n.deleteAction);

  Future<AppHarness> openTopic(
    WidgetTester tester, {
    bool isOnlyTopic = false,
  }) async {
    seedFinishedOwner();
    final app = AppHarness(tester);
    app.learningTopics.items.add(aLearningTopic(title: 'Dart isolates'));
    if (!isOnlyTopic) {
      app.learningTopics.items.add(
        aLearningTopic(id: 2, title: 'SQLite FTS5', source: 'Docs'),
      );
    }
    await app.launch();
    final router = GoRouter.of(tester.element(find.byType(AppNavigationBar)));
    router.go(AppRoutes.learning);
    await tester.pumpAndSettle();
    router.go(AppRoutes.learningTopic(1));
    await tester.pumpAndSettle();
    return app;
  }

  testWidgets('Delete asks with the undo note, and Cancel keeps the topic', (
    tester,
  ) async {
    final app = await openTopic(tester);
    await app.tap(deleteButton);
    expect(find.text(l10n.deleteTitle), findsOneWidget);
    expect(find.text(l10n.deleteBody), findsOneWidget);
    expect(find.text(l10n.deleteConfirm), findsOneWidget);
    expect(find.text(l10n.cancel), findsOneWidget);
    await app.tapText(l10n.cancel);
    expect(app.learningTopics.items, hasLength(2));
    expect(find.text('Dart isolates'), findsOneWidget);
    await app.close();
  });

  testWidgets('dismissing the question deletes nothing', (tester) async {
    final app = await openTopic(tester);
    await app.tap(deleteButton);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text(l10n.deleteTitle), findsNothing);
    expect(app.learningTopics.deleted, isEmpty);
    await app.close();
  });

  testWidgets('confirming opens the list without the topic', (tester) async {
    final app = await openTopic(tester);
    await app.tap(deleteButton);
    await app.tapText(l10n.deleteConfirm);
    expect(app.learningTopics.deleted.keys, [1]);
    expect(find.text('Dart isolates'), findsNothing);
    expect(find.text('SQLite FTS5'), findsOneWidget);
    await app.close();
  });

  testWidgets('deleting the last topic shows the empty state', (tester) async {
    final app = await openTopic(tester, isOnlyTopic: true);
    await app.tap(deleteButton);
    await app.tapText(l10n.deleteConfirm);
    expect(find.text(l10n.learningEmptyTitle), findsOneWidget);
    await app.close();
  });

  testWidgets('a second confirm while deleting is ignored', (tester) async {
    final app = await openTopic(tester);
    final hold = app.learningTopics.holdDelete = Completer<void>();
    await app.tap(deleteButton);
    await app.tapText(l10n.deleteConfirm);
    await app.tap(deleteButton);
    await app.tapText(l10n.deleteConfirm);
    hold.complete();
    await tester.pumpAndSettle();
    expect(app.learningTopics.deleted.keys, [1]);
    expect(find.text(l10n.couldNotSave), findsNothing);
    expect(find.text('SQLite FTS5'), findsOneWidget);
    await app.close();
  });
}
