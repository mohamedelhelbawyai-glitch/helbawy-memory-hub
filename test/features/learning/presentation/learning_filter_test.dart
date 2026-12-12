import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:my_hub/features/home/presentation/widgets/home_learning_row.dart';
import 'package:my_hub/features/learning/domain/entities/learning_priority.dart';
import 'package:my_hub/features/learning/domain/entities/learning_stage.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';
import 'package:my_hub/navigation/app_routes.dart';
import 'package:my_hub/shared/widgets/layout/app_navigation_bar.dart';

import '../../../support/app_harness.dart';
import '../../../support/fakes.dart';
import '../../../support/learning_fakes.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));
  final filterButton = find.widgetWithText(OutlinedButton, l10n.listFilterSort);

  Future<AppHarness> openList(
    WidgetTester tester, {
    bool withLearningTabItem = true,
  }) async {
    seedFinishedOwner();
    final app = AppHarness(tester);
    app.learningTopics.items.addAll([
      aLearningTopic(
        id: 1,
        title: 'Zeta isolates',
        priority: LearningPriority.high,
        reviewOn: DateTime(2026, 12, 25),
        tags: const ['Dart'],
        isFavorite: true,
        updatedAt: DateTime(2026, 12, 10),
      ),
      aLearningTopic(
        id: 2,
        title: 'Alpha streams',
        priority: LearningPriority.low,
        reviewOn: DateTime(2026, 12, 15),
        tags: const ['dart', 'async'],
        updatedAt: DateTime(2026, 12, 20),
      ),
      aLearningTopic(
        id: 3,
        title: 'Mid undated',
        priority: LearningPriority.medium,
        reviewOn: null,
        updatedAt: DateTime(2026, 12, 5),
      ),
      if (withLearningTabItem)
        aLearningTopic(
          id: 4,
          title: 'Active study',
          priority: LearningPriority.high,
          stage: LearningStage.learning,
          tags: const ['async'],
          isFavorite: true,
          updatedAt: DateTime(2026, 12, 18),
        ),
    ]);
    await app.launch();
    GoRouter.of(tester.element(find.byType(AppNavigationBar)))
        .go(AppRoutes.learning);
    await tester.pumpAndSettle();
    return app;
  }

  Finder chip(String label) => find.ancestor(
    of: find.text(label),
    matching: find.byWidgetPredicate(
      (widget) => widget is ChoiceChip || widget is FilterChip,
    ),
  );

  Future<void> show(AppHarness app) async {
    await app.tap(find.textContaining('Show '));
  }

  double topOf(WidgetTester tester, String text) =>
      tester.getTopLeft(find.text(text)).dy;

  testWidgets('the sheet offers sort, favorites, priorities and merged tags', (
    tester,
  ) async {
    final app = await openList(tester);
    await app.tap(filterButton);

    expect(find.text('// ${l10n.listSortBy}'), findsOneWidget);
    expect(chip(l10n.learningSortDefault), findsOneWidget);
    expect(chip(l10n.learningSortReviewDate), findsOneWidget);
    expect(chip(l10n.listSortTitle), findsOneWidget);
    expect(chip(l10n.listSortUpdated), findsOneWidget);
    expect(find.text(l10n.listFavoritesOnly), findsOneWidget);
    expect(find.text('// ${l10n.fieldPriority}'), findsOneWidget);
    for (final priority in [
      l10n.learningPriorityLow,
      l10n.learningPriorityMedium,
      l10n.learningPriorityHigh,
    ]) {
      expect(chip(priority), findsOneWidget);
    }
    // Alpha streams (updated Dec 20) uses 'dart', newer than Zeta isolates (Dec 10) 'Dart'.
    expect(find.text('#dart'), findsOneWidget);
    expect(find.text('#Dart'), findsNothing);
    expect(find.text('#async'), findsOneWidget);
    // Live count reflects only the selected stage tab (3 in To learn, ignoring Learning tab).
    expect(find.text(l10n.listShowCount(3)), findsOneWidget);

    await app.tap(chip(l10n.learningPriorityHigh));
    expect(find.text(l10n.listShowCount(1)), findsOneWidget);
    await app.tap(find.widgetWithText(TextButton, l10n.listClearAll));
    expect(find.text(l10n.listShowCount(3)), findsOneWidget);

    await app.close();
  });

  testWidgets('no tags hides the tags section', (tester) async {
    seedFinishedOwner();
    final app = AppHarness(tester)..learningTopics.items.add(aLearningTopic());
    await app.launch();
    GoRouter.of(tester.element(find.byType(AppNavigationBar)))
        .go(AppRoutes.learning);
    await tester.pumpAndSettle();
    await app.tap(filterButton);

    expect(find.text('// ${l10n.fieldTags}'), findsNothing);
    await app.close();
  });

  testWidgets('empty list hides the filter button', (tester) async {
    seedFinishedOwner();
    final app = AppHarness(tester);
    await app.launch();
    GoRouter.of(tester.element(find.byType(AppNavigationBar)))
        .go(AppRoutes.learning);
    await tester.pumpAndSettle();

    expect(filterButton, findsNothing);
    expect(find.text(l10n.learningEmptyTitle), findsOneWidget);
    await app.close();
  });

  testWidgets('dismissing the sheet changes nothing', (tester) async {
    final app = await openList(tester);
    await app.tap(filterButton);
    await app.tap(chip(l10n.learningPriorityHigh));
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();

    expect(find.text('Alpha streams'), findsOneWidget);
    expect(filterButton, findsOneWidget);
    await app.close();
  });

  testWidgets('priorities, tags and favorites combine', (tester) async {
    final app = await openList(tester);
    await app.tap(filterButton);
    await app.tap(chip(l10n.learningPriorityHigh));
    await app.tap(chip('#dart'));
    await app.tap(find.text(l10n.listFavoritesOnly));
    expect(find.text(l10n.listShowCount(1)), findsOneWidget);
    await show(app);

    expect(find.text('Zeta isolates'), findsOneWidget);
    expect(find.text('Alpha streams'), findsNothing);
    expect(find.text('Mid undated'), findsNothing);
    expect(find.text(l10n.listFilterSortCount(3)), findsOneWidget);
    await app.close();
  });

  testWidgets('all four sort orders work', (tester) async {
    final app = await openList(tester);

    // Default: Priority, then review date -> High (Zeta), Medium (Mid), Low (Alpha).
    expect(
      topOf(tester, 'Zeta isolates'),
      lessThan(topOf(tester, 'Mid undated')),
    );
    expect(
      topOf(tester, 'Mid undated'),
      lessThan(topOf(tester, 'Alpha streams')),
    );

    // Review date (soonest first, undated last) -> Alpha (Dec 15), Zeta (Dec 25), Mid (null).
    await app.tap(filterButton);
    await app.tap(chip(l10n.learningSortReviewDate));
    await show(app);
    expect(
      topOf(tester, 'Alpha streams'),
      lessThan(topOf(tester, 'Zeta isolates')),
    );
    expect(
      topOf(tester, 'Zeta isolates'),
      lessThan(topOf(tester, 'Mid undated')),
    );
    expect(
      find.text(l10n.listSortChip(l10n.learningSortReviewDate)),
      findsOneWidget,
    );

    // Title A to Z -> Alpha, Mid, Zeta.
    await app.tap(find.text(l10n.listFilterSortCount(1)));
    await app.tap(chip(l10n.listSortTitle));
    await show(app);
    expect(
      topOf(tester, 'Alpha streams'),
      lessThan(topOf(tester, 'Mid undated')),
    );
    expect(
      topOf(tester, 'Mid undated'),
      lessThan(topOf(tester, 'Zeta isolates')),
    );

    // Recently updated -> Alpha (Dec 20), Zeta (Dec 10), Mid (Dec 5).
    await app.tap(find.text(l10n.listFilterSortCount(1)));
    await app.tap(chip(l10n.listSortUpdated));
    await show(app);
    expect(
      topOf(tester, 'Alpha streams'),
      lessThan(topOf(tester, 'Zeta isolates')),
    );
    expect(
      topOf(tester, 'Zeta isolates'),
      lessThan(topOf(tester, 'Mid undated')),
    );

    await app.close();
  });

  testWidgets('chips remove one filter each and Clear all removes all', (
    tester,
  ) async {
    final app = await openList(tester);
    await app.tap(filterButton);
    await app.tap(find.text(l10n.listFavoritesOnly));
    await app.tap(chip(l10n.learningPriorityHigh));
    await app.tap(chip(l10n.listSortTitle));
    await show(app);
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
    expect(find.text('Alpha streams'), findsOneWidget);
    await app.close();
  });

  testWidgets(
    'no matches offers Clear all while an empty tab still shows stage summary',
    (tester) async {
      final app = await openList(tester);
      await app.tap(filterButton);
      await app.tap(find.text(l10n.listFavoritesOnly));
      await app.tap(chip(l10n.learningPriorityLow));
      await show(app);

      // Non-empty To learn tab with 0 filter matches -> No matches.
      expect(find.text(l10n.listNoMatchesTitle), findsOneWidget);
      expect(find.text(l10n.learningNoMatchesBody), findsOneWidget);

      // Empty Learned tab still shows "Learned · 0" even with filters active.
      await app.tapText(l10n.learningStageLearned);
      expect(
        find.text(l10n.learningTabSummary(l10n.learningStageLearned, 0)),
        findsOneWidget,
      );
      expect(find.text(l10n.listNoMatchesTitle), findsNothing);

      // Back to To learn tab -> Clear all clears filters and shows all 3 topics.
      await app.tap(
        find.descendant(
          of: find.byType(TabBar),
          matching: find.text(l10n.learningStageToLearn),
        ),
      );
      await app.tap(find.widgetWithText(OutlinedButton, l10n.listClearAll));
      expect(find.text(l10n.listNoMatchesTitle), findsNothing);
      expect(filterButton, findsOneWidget);
      expect(find.text('Zeta isolates'), findsOneWidget);
      await app.close();
    },
  );

  testWidgets(
    'switching tabs preserves filters and sort while tab counts ignore filters',
    (tester) async {
      final app = await openList(tester);
      await app.tap(filterButton);
      await app.tap(find.text(l10n.listFavoritesOnly));
      await app.tap(chip(l10n.listSortTitle));
      await show(app);

      // Tab counts stay 3, 1, 0 (ignoring filters).
      expect(
        find.descendant(of: find.byType(TabBar), matching: find.text('3')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: find.byType(TabBar), matching: find.text('1')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: find.byType(TabBar), matching: find.text('0')),
        findsOneWidget,
      );

      // Switch to Learning tab: filters & sort remain active.
      await app.tapText(l10n.learningStageLearning);
      expect(find.text(l10n.listFilterSortCount(2)), findsOneWidget);
      expect(find.text('Active study'), findsOneWidget);
      await app.close();
    },
  );

  testWidgets('detail Back keeps filters and sort; Home resets tab and query', (
    tester,
  ) async {
    final app = await openList(tester);
    await app.tapText(l10n.learningStageLearning);
    await app.tap(filterButton);
    await app.tap(chip(l10n.learningPriorityHigh));
    await show(app);
    await app.tapText('Active study');
    await app.tap(find.byType(BackButton));

    expect(find.text(l10n.listFilterSortCount(1)), findsOneWidget);
    expect(find.text('Active study'), findsOneWidget);

    await app.tap(find.byType(BackButton));
    await app.tap(find.byType(HomeLearningRow));
    expect(filterButton, findsOneWidget);
    final tabBar = tester.widget<TabBar>(find.byType(TabBar));
    expect(tabBar.controller!.index, 0);
    expect(find.text('Zeta isolates'), findsOneWidget);
    await app.close();
  });
}
