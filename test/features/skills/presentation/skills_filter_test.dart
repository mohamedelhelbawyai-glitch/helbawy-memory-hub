import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:my_hub/features/home/presentation/widgets/home_skills_row.dart';
import 'package:my_hub/features/skills/domain/entities/skill_level.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';
import 'package:my_hub/navigation/app_routes.dart';
import 'package:my_hub/shared/widgets/layout/app_navigation_bar.dart';

import '../../../support/app_harness.dart';
import '../../../support/fakes.dart';
import '../../../support/skill_fakes.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));
  final filterButton = find.widgetWithText(OutlinedButton, l10n.listFilterSort);

  Future<AppHarness> openList(WidgetTester tester) async {
    seedFinishedOwner();
    final app = AppHarness(tester);
    app.skills.items.addAll([
      aSkill(
        id: 1,
        name: 'Dart',
        category: 'Programming',
        level: SkillLevel.advanced,
        lastUsed: DateTime(2026, 11, 1),
        tags: ['Mobile'],
        isFavorite: true,
      ),
      aSkill(
        id: 2,
        name: 'Go',
        category: 'Programming',
        level: SkillLevel.beginner,
        lastUsed: DateTime(2026, 12, 1),
        tags: ['mobile', 'backend'],
        updatedAt: DateTime(2026, 11, 1),
      ),
      aSkill(
        id: 3,
        name: 'Basic',
        category: 'Programming',
        level: SkillLevel.beginner,
      ),
      aSkill(
        id: 4,
        name: 'Figma',
        category: 'Design',
        level: SkillLevel.intermediate,
      ),
    ]);
    await app.launch();
    GoRouter.of(tester.element(find.byType(AppNavigationBar)))
        .go(AppRoutes.skills);
    await tester.pumpAndSettle();
    return app;
  }

  Finder chip(String label) => find.ancestor(
    of: find.text(label),
    matching: find.byWidgetPredicate(
      (widget) => widget is ChoiceChip || widget is FilterChip,
    ),
  );

  Future<void> show(AppHarness app, WidgetTester tester) async {
    await app.tester.ensureVisible(find.textContaining('Show '));
    await app.tap(find.textContaining('Show '));
  }

  double topOf(WidgetTester tester, String text) =>
      tester.getTopLeft(find.text(text)).dy;

  testWidgets('the sheet offers sort, favorites, levels and merged tags', (
    tester,
  ) async {
    final app = await openList(tester);
    await app.tap(filterButton);

    expect(find.text('// ${l10n.listSortBy}'), findsOneWidget);
    expect(chip(l10n.skillsSortName), findsOneWidget);
    expect(chip(l10n.fieldLastUsed), findsOneWidget);
    expect(find.text(l10n.listSortUpdated), findsNothing);
    expect(find.text(l10n.listFavoritesOnly), findsOneWidget);
    expect(find.text('// ${l10n.fieldLevel}'), findsOneWidget);
    for (final level in [
      l10n.skillLevelBeginner,
      l10n.skillLevelIntermediate,
      l10n.skillLevelAdvanced,
    ]) {
      expect(chip(level), findsOneWidget);
    }
    expect(find.text('#Mobile'), findsOneWidget);
    expect(find.text('#mobile'), findsNothing);
    expect(find.text('#backend'), findsOneWidget);
    expect(find.text(l10n.listShowCount(4)), findsOneWidget);
    await app.close();
  });

  testWidgets('no tags hides the tags section', (tester) async {
    seedFinishedOwner();
    final app = AppHarness(tester)..skills.items.add(aSkill());
    await app.launch();
    GoRouter.of(tester.element(find.byType(AppNavigationBar)))
        .go(AppRoutes.skills);
    await tester.pumpAndSettle();
    await app.tap(filterButton);

    expect(find.text('// ${l10n.fieldTags}'), findsNothing);
    await app.close();
  });

  testWidgets('dismissing the sheet changes nothing', (tester) async {
    final app = await openList(tester);
    await app.tap(filterButton);
    await app.tap(chip(l10n.skillLevelAdvanced));
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();

    expect(find.text('Go'), findsOneWidget);
    expect(filterButton, findsOneWidget);
    await app.close();
  });

  testWidgets('levels, tags and favorites combine; empty groups hide', (
    tester,
  ) async {
    final app = await openList(tester);
    await app.tap(filterButton);
    await app.tap(chip(l10n.skillLevelBeginner));
    expect(find.text(l10n.listShowCount(2)), findsOneWidget);
    await app.tap(chip('#Mobile'));
    expect(find.text(l10n.listShowCount(1)), findsOneWidget);
    await show(app, tester);

    expect(find.text('Go'), findsOneWidget);
    expect(find.text('Dart'), findsNothing);
    expect(find.text('Basic'), findsNothing);
    expect(find.text('// Design'), findsNothing);
    expect(find.text(l10n.listFilterSortCount(2)), findsOneWidget);
    await app.close();
  });

  testWidgets('Last used sorts inside each group, undated last', (
    tester,
  ) async {
    final app = await openList(tester);
    await app.tap(filterButton);
    await app.tap(chip(l10n.fieldLastUsed));
    await show(app, tester);

    expect(topOf(tester, 'Go'), lessThan(topOf(tester, 'Dart')));
    expect(topOf(tester, 'Dart'), lessThan(topOf(tester, 'Basic')));
    expect(find.text(l10n.listSortChip(l10n.fieldLastUsed)), findsOneWidget);
    await app.close();
  });

  testWidgets('chips remove one filter each and Clear all removes all', (
    tester,
  ) async {
    final app = await openList(tester);
    await app.tap(filterButton);
    await app.tap(find.text(l10n.listFavoritesOnly));
    await app.tap(chip(l10n.skillLevelAdvanced));
    await app.tap(chip(l10n.fieldLastUsed));
    await show(app, tester);
    expect(find.text(l10n.listFilterSortCount(3)), findsOneWidget);

    final favoritesChip = find.widgetWithText(
      InputChip,
      l10n.listFavoritesOnly,
    );
    await app.tap(
      find.descendant(
        of: favoritesChip,
        matching: find.byTooltip(l10n.listRemoveFilter),
      ),
    );
    expect(find.text(l10n.listFilterSortCount(2)), findsOneWidget);

    await app.tapText(l10n.listClearAll);
    expect(filterButton, findsOneWidget);
    expect(find.byType(InputChip), findsNothing);
    expect(find.text('Figma'), findsOneWidget);
    await app.close();
  });

  testWidgets('no matches offers Clear all, which clears filters and sort', (
    tester,
  ) async {
    final app = await openList(tester);
    await app.tap(filterButton);
    await app.tap(find.text(l10n.listFavoritesOnly));
    await app.tap(chip(l10n.skillLevelBeginner));
    await app.tap(chip(l10n.fieldLastUsed));
    await show(app, tester);

    expect(find.text(l10n.listNoMatchesTitle), findsOneWidget);
    expect(find.text(l10n.skillsNoMatchesBody), findsOneWidget);
    await app.tap(find.widgetWithText(OutlinedButton, l10n.listClearAll));

    expect(find.text(l10n.listNoMatchesTitle), findsNothing);
    expect(filterButton, findsOneWidget);
    expect(find.text('Dart'), findsOneWidget);
    await app.close();
  });

  testWidgets('the detail keeps the filters; Home resets them', (tester) async {
    final app = await openList(tester);
    await app.tap(filterButton);
    await app.tap(chip(l10n.skillLevelIntermediate));
    await show(app, tester);
    await app.tapText('Figma');
    await app.tap(find.byType(BackButton));

    expect(find.text(l10n.listFilterSortCount(1)), findsOneWidget);
    expect(find.text('Dart'), findsNothing);

    await app.tap(find.byType(BackButton));
    await app.tap(find.byType(HomeSkillsRow));
    expect(filterButton, findsOneWidget);
    expect(find.text('Dart'), findsOneWidget);
    await app.close();
  });
}
