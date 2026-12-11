import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/skills/domain/entities/skill_level.dart';
import 'package:my_hub/features/skills/presentation/bloc/skill_form_bloc.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';
import 'package:my_hub/navigation/app_routes.dart';
import 'package:my_hub/shared/widgets/layout/app_navigation_bar.dart';

import '../../../support/app_harness.dart';
import '../../../support/fakes.dart';
import '../../../support/skill_fakes.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  GoRouter routerOf(WidgetTester tester) => GoRouter.of(
    tester.element(find.byType(AppNavigationBar, skipOffstage: false)),
  );

  String pathOf(WidgetTester tester) =>
      routerOf(tester).routerDelegate.currentConfiguration.uri.path;

  Future<AppHarness> openEditor(
    WidgetTester tester, {
    DateTime? lastUsed,
    void Function(AppHarness app)? arrange,
  }) async {
    seedFinishedOwner();
    final app = AppHarness(tester);
    app.skills.items.add(
      aSkill(
        name: 'Dart',
        category: 'Programming',
        level: SkillLevel.intermediate,
        lastUsed: lastUsed,
        notes: 'Daily',
        tags: ['mobile'],
      ),
    );
    arrange?.call(app);
    await app.launch();
    routerOf(tester).go(AppRoutes.skills);
    await tester.pumpAndSettle();
    await app.tapText('Dart');
    await app.tap(find.byTooltip(l10n.editAction));
    return app;
  }

  Finder input(SkillTextField field) => find.descendant(
    of: find.byKey(ValueKey(field)),
    matching: find.byType(TextField),
  );

  Future<void> type(WidgetTester tester, Finder field, String text) async {
    await tester.enterText(field, text);
    await tester.pump();
  }

  Future<void> pressBack(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  }

  String textOf(WidgetTester tester, SkillTextField field) =>
      tester.widget<TextField>(input(field)).controller!.text;

  testWidgets('Edit opens Edit skill filled with the skill', (tester) async {
    final app = await openEditor(tester);

    expect(pathOf(tester), AppRoutes.skillEdit(1));
    expect(find.text(l10n.skillsEditTitle), findsOneWidget);
    expect(textOf(tester, SkillTextField.name), 'Dart');
    expect(textOf(tester, SkillTextField.category), 'Programming');
    expect(textOf(tester, SkillTextField.notes), 'Daily');
    expect(find.text(l10n.skillYears(3)), findsOneWidget);
    expect(find.text('mobile'), findsOneWidget);
    expect(
      tester
          .widget<SegmentedButton<SkillLevel>>(
            find.byType(SegmentedButton<SkillLevel>),
          )
          .selected,
      {SkillLevel.intermediate},
    );
    expect(find.text(l10n.saveChanges), findsOneWidget);
    expect(
      tester.widget<TextField>(input(SkillTextField.name)).autofocus,
      isFalse,
    );
    await app.close();
  });

  testWidgets('Save changes returns to the detail with Saved', (tester) async {
    final app = await openEditor(tester);

    await type(tester, input(SkillTextField.category), 'Languages');
    await app.tapText(l10n.saveChanges);

    expect(pathOf(tester), AppRoutes.skill(1));
    expect(find.text(l10n.savedTitle), findsOneWidget);
    expect(find.text('Languages'), findsOneWidget);
    await app.close();
  });

  testWidgets('Save changes without changes leaves without Saved', (
    tester,
  ) async {
    final app = await openEditor(tester);

    await app.tapText(l10n.saveChanges);

    expect(pathOf(tester), AppRoutes.skill(1));
    expect(find.text(l10n.savedTitle), findsNothing);
    expect(app.skills.updated, isEmpty);
    await app.close();
  });

  testWidgets('Back and Cancel without changes leave without asking', (
    tester,
  ) async {
    final app = await openEditor(tester);

    await pressBack(tester);
    expect(find.text(l10n.discardTitle), findsNothing);
    expect(pathOf(tester), AppRoutes.skill(1));

    await app.tap(find.byTooltip(l10n.editAction));
    await app.tapText(l10n.cancel);
    expect(find.text(l10n.discardTitle), findsNothing);
    expect(pathOf(tester), AppRoutes.skill(1));
    await app.close();
  });

  testWidgets('Back with changes asks; Keep editing stays, Discard leaves', (
    tester,
  ) async {
    final app = await openEditor(tester);

    await app.tapText(l10n.skillLevelAdvanced);
    await pressBack(tester);
    expect(find.text(l10n.discardTitle), findsOneWidget);
    await app.tapText(l10n.keepEditing);
    expect(find.text(l10n.skillsEditTitle), findsOneWidget);

    await pressBack(tester);
    await app.tapText(l10n.discard);
    expect(pathOf(tester), AppRoutes.skill(1));
    expect(app.skills.updated, isEmpty);
    await app.close();
  });

  testWidgets('a rename to another skill can open it; Back returns to the '
      'edited skill', (tester) async {
    final app = await openEditor(
      tester,
      arrange: (app) => app.skills.items.add(aSkill(id: 2, name: 'Go')),
    );

    await type(tester, input(SkillTextField.name), 'go');
    await app.tapText(l10n.saveChanges);
    expect(find.text(l10n.skillDuplicateTitle), findsOneWidget);
    await app.tapText(l10n.skillOpenExisting);
    await app.tapText(l10n.discard);

    expect(find.text(l10n.skillsEditTitle), findsNothing);
    expect(find.text('Go'), findsOneWidget);
    await app.tap(find.byType(BackButton));
    expect(pathOf(tester), AppRoutes.skill(1));
    expect(find.text('Dart'), findsOneWidget);
    await app.close();
  });

  testWidgets('a skill deleted meanwhile is gone on save', (tester) async {
    final app = await openEditor(tester);

    await type(tester, input(SkillTextField.category), 'Languages');
    app.skills.updateFailure = FailureKind.notFound;
    await app.tapText(l10n.saveChanges);

    expect(find.text(l10n.goneTitle), findsOneWidget);
    await app.close();
  });

  testWidgets('a stored future Last used is kept on save', (tester) async {
    final app = await openEditor(tester, lastUsed: DateTime(2027, 2, 1));

    expect(find.text('1 Feb 2027'), findsOneWidget);
    await type(tester, input(SkillTextField.category), 'Languages');
    await app.tapText(l10n.saveChanges);

    expect(app.skills.updated.single.$2.lastUsed, DateTime(2027, 2, 1));
    await app.close();
  });
}
