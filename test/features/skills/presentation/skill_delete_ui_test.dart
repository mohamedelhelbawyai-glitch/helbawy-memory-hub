import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';
import 'package:my_hub/navigation/app_routes.dart';
import 'package:my_hub/shared/widgets/layout/app_navigation_bar.dart';

import '../../../support/app_harness.dart';
import '../../../support/fakes.dart';
import '../../../support/skill_fakes.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));
  final deleteButton = find.byTooltip(l10n.deleteAction);

  Future<AppHarness> openSkill(
    WidgetTester tester, {
    bool isOnlySkill = false,
  }) async {
    seedFinishedOwner();
    final app = AppHarness(tester);
    app.skills.items.add(aSkill(name: 'Dart', category: 'Programming'));
    if (!isOnlySkill) {
      app.skills.items.add(aSkill(id: 2, name: 'Figma', category: 'Design'));
    }
    await app.launch();
    final router = GoRouter.of(tester.element(find.byType(AppNavigationBar)));
    router.go(AppRoutes.skills);
    await tester.pumpAndSettle();
    router.go(AppRoutes.skill(1));
    await tester.pumpAndSettle();
    return app;
  }

  testWidgets('Delete asks with the undo note, and Cancel keeps the skill', (
    tester,
  ) async {
    final app = await openSkill(tester);
    await app.tap(deleteButton);
    expect(find.text(l10n.deleteTitle), findsOneWidget);
    expect(find.text(l10n.deleteBody), findsOneWidget);
    expect(find.text(l10n.deleteConfirm), findsOneWidget);
    expect(find.text(l10n.cancel), findsOneWidget);
    await app.tapText(l10n.cancel);
    expect(app.skills.items, hasLength(2));
    expect(find.text('Dart'), findsOneWidget);
    await app.close();
  });

  testWidgets('dismissing the question deletes nothing', (tester) async {
    final app = await openSkill(tester);
    await app.tap(deleteButton);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text(l10n.deleteTitle), findsNothing);
    expect(app.skills.deleted, isEmpty);
    await app.close();
  });

  testWidgets('confirming opens the list without the skill or its group', (
    tester,
  ) async {
    final app = await openSkill(tester);
    await app.tap(deleteButton);
    await app.tapText(l10n.deleteConfirm);
    expect(app.skills.deleted.keys, [1]);
    expect(find.text('Dart'), findsNothing);
    expect(find.text('// Programming'), findsNothing);
    expect(find.text('Figma'), findsOneWidget);
    await app.close();
  });

  testWidgets('deleting the last skill shows the empty state', (tester) async {
    final app = await openSkill(tester, isOnlySkill: true);
    await app.tap(deleteButton);
    await app.tapText(l10n.deleteConfirm);
    expect(find.text(l10n.skillsEmptyTitle), findsOneWidget);
    await app.close();
  });

  testWidgets('a second confirm while deleting is ignored', (tester) async {
    final app = await openSkill(tester);
    final hold = app.skills.holdDelete = Completer<void>();
    await app.tap(deleteButton);
    await app.tapText(l10n.deleteConfirm);
    await app.tap(deleteButton);
    await app.tapText(l10n.deleteConfirm);
    hold.complete();
    await tester.pumpAndSettle();
    expect(app.skills.deleted.keys, [1]);
    expect(find.text(l10n.couldNotSave), findsNothing);
    expect(find.text('Figma'), findsOneWidget);
    await app.close();
  });
}
