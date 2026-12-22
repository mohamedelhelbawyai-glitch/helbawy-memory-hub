import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:my_hub/features/goals/domain/usecases/load_goals.dart';
import 'package:my_hub/features/goals/domain/usecases/set_goal_favorite.dart';
import 'package:my_hub/features/goals/domain/usecases/watch_goals.dart';
import 'package:my_hub/features/goals/presentation/bloc/goals_list_cubit.dart';
import 'package:my_hub/features/home/presentation/widgets/home_goals_row.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';
import 'package:my_hub/navigation/app_routes.dart';
import 'package:my_hub/shared/goal_overview/domain/entities/goal_status.dart';
import 'package:my_hub/shared/widgets/layout/app_navigation_bar.dart';

import '../../../support/app_harness.dart';
import '../../../support/fakes.dart';
import '../../../support/goal_fakes.dart';
import '../../../support/goal_query.dart';

void main() {
  group('GoalsListCubit search and filters', () {
    late FakeGoalRepository goals;
    late GoalsListCubit cubit;

    setUp(() {
      goals = FakeGoalRepository();
      cubit = GoalsListCubit(
        loadGoals: LoadGoals(goals),
        watchGoals: WatchGoals(goals),
        setFavorite: SetGoalFavorite(goals),
      );
    });

    tearDown(() => cubit.close());

    GoalsListLoadedState loaded() => cubit.state as GoalsListLoadedState;

    List<String> titles() => [for (final goal in loaded().shown) goal.title];

    Future<void> seed() async {
      goals.items.addAll([
        aGoal(
          id: 1,
          title: 'Run a marathon',
          tags: const ['health'],
          updatedAt: DateTime(2026, 12, 5),
          targetDate: DateTime(2027, 3, 1),
        ),
        aGoal(
          id: 2,
          title: 'Read books',
          tags: const ['Learning'],
          updatedAt: DateTime(2026, 12, 4),
          isFavorite: true,
        ),
        aGoal(
          id: 3,
          title: 'Cook weekly',
          tags: const ['health', 'home'],
          updatedAt: DateTime(2026, 12, 3),
          targetDate: DateTime(2027, 1, 1),
        ),
        aGoal(
          id: 4,
          title: 'Plan a trip',
          status: GoalStatus.planned,
          tags: const ['travel'],
        ),
      ]);
      await cubit.load();
    }

    test('search matches title or tag, ignoring case', () async {
      await seed();
      cubit.search('RUN');
      expect(titles(), ['Run a marathon']);
      cubit.search('learn');
      expect(titles(), ['Read books']);
    });

    test('search, filters and sort apply only to the selected tab and keep the counts', () async {
      await seed();
      cubit.search('a');
      expect(loaded().counts[GoalStatus.inProgress], 3);
      expect(loaded().counts[GoalStatus.planned], 1);
      cubit.selectStatus(GoalStatus.planned);
      expect(titles(), ['Plan a trip']);
      expect(loaded().query.search, 'a');
    });

    test('applyQuery keeps the tab and the search', () async {
      await seed();
      cubit.selectStatus(GoalStatus.planned);
      cubit.search('trip');
      cubit.applyFilters(
        goalQuery(favoritesOnly: true, sort: sortTitleAToZ).filters,
      );
      expect(
        loaded().query,
        goalQuery(
          status: GoalStatus.planned,
          search: 'trip',
          favoritesOnly: true,
          sort: sortTitleAToZ,
        ),
      );
    });

    test('tags match any of the chosen tags', () async {
      await seed();
      cubit.applyFilters(goalQuery(tags: {'Learning', 'home'}).filters);
      expect(titles(), ['Read books', 'Cook weekly']);
    });

    test('favorites only shows starred goals', () async {
      await seed();
      cubit.applyFilters(goalQuery(favoritesOnly: true).filters);
      expect(titles(), ['Read books']);
    });

    test('target date sort puts goals without a date last', () async {
      await seed();
      cubit.applyFilters(goalQuery(sort: sortTargetDate).filters);
      expect(titles(), ['Cook weekly', 'Run a marathon', 'Read books']);
    });

    test('title sort is alphabetical', () async {
      await seed();
      cubit.applyFilters(goalQuery(sort: sortTitleAToZ).filters);
      expect(titles(), ['Cook weekly', 'Read books', 'Run a marathon']);
    });

    test('each remove drops only its own filter', () async {
      await seed();
      cubit.applyFilters(
        goalQuery(
          favoritesOnly: true,
          tags: {'health', 'home'},
          sort: sortTargetDate,
        ).filters,
      );
      expect(loaded().query.activeFilterCount, 4);
      final all = loaded().query.filters;
      cubit.applyFilters(all.copyWith(tags: {...all.tags}..remove('home')));
      expect(loaded().query.tags, {'health'});
      cubit.applyFilters(loaded().query.filters.copyWith(favoritesOnly: false));
      expect(loaded().query.favoritesOnly, isFalse);
      cubit.applyFilters(loaded().query.filters.withSort(null));
      expect(loaded().query.sort, isNull);
      expect(loaded().query.tags, {'health'});
    });

    test('clearFilters keeps the search', () async {
      await seed();
      cubit.search('run');
      cubit.applyFilters(goalQuery(favoritesOnly: true).filters);
      cubit.clearFilters();
      expect(loaded().query, goalQuery(search: 'run'));
    });

    test('clearAll also empties the search but keeps the tab', () async {
      await seed();
      cubit.selectStatus(GoalStatus.planned);
      cubit.search('zzz');
      cubit.applyFilters(goalQuery(tags: {'travel'}).filters);
      cubit.clearAll();
      expect(loaded().query, goalQuery(status: GoalStatus.planned));
    });

    test('a reload keeps the search and filters', () async {
      await seed();
      cubit.search('run');
      cubit.applyFilters(goalQuery(sort: sortTitleAToZ).filters);
      goals.items.add(aGoal(id: 5, title: 'Run daily'));
      goals.notifyChanged();
      await pumpEventQueue();
      expect(titles(), ['Run a marathon', 'Run daily']);
      expect(loaded().query.sort, sortTitleAToZ);
    });

    test('a search before the first read still applies', () async {
      cubit.search('read');
      await seed();
      expect(titles(), ['Read books']);
    });
  });

  group('Goals list search, filter and sort', () {
    final l10n = lookupAppLocalizations(const Locale('en'));

    GoRouter routerOf(WidgetTester tester) =>
        GoRouter.of(tester.element(find.byType(AppNavigationBar)));

    Future<void> go(WidgetTester tester, String location) async {
      routerOf(tester).go(location);
      await tester.pumpAndSettle();
    }

    Future<AppHarness> openList(
      WidgetTester tester, {
      void Function(AppHarness app)? arrange,
    }) async {
      seedFinishedOwner();
      final app = AppHarness(tester);
      arrange?.call(app);
      await app.launch();
      await go(tester, AppRoutes.goals);
      return app;
    }

    Finder tab(String text) =>
        find.descendant(of: find.byType(Tab), matching: find.text(text));

    Finder searchField() => find.byType(TextField);
    String searchText(WidgetTester tester) =>
        tester.widget<TextField>(searchField()).controller!.text;
    Future<void> search(WidgetTester tester, String text) async {
      await tester.enterText(searchField(), text);
      await tester.pumpAndSettle();
    }

    Future<void> openSheet(AppHarness app) =>
        app.tap(find.textContaining('Filter and sort'));
    void seedTagged(AppHarness app) => app.goals.items.addAll([
      aGoal(
        id: 1,
        title: 'Run a marathon',
        tags: const ['health'],
        updatedAt: DateTime(2026, 12, 5),
        targetDate: DateTime(2027, 3, 1),
      ),
      aGoal(
        id: 2,
        title: 'Read books',
        tags: const ['learning'],
        updatedAt: DateTime(2026, 12, 4),
        isFavorite: true,
      ),
      aGoal(
        id: 3,
        title: 'Cook weekly',
        tags: const ['health', 'home'],
        updatedAt: DateTime(2026, 12, 3),
        targetDate: DateTime(2027, 1, 1),
      ),
      aGoal(
        id: 4,
        title: 'Plan a trip',
        status: GoalStatus.planned,
        tags: const ['travel'],
      ),
    ]);
    double topOf(WidgetTester tester, String text) =>
        tester.getTopLeft(find.text(text)).dy;

    testWidgets('search narrows the tab by title or tag, ignoring case', (
      tester,
    ) async {
      final app = await openList(tester, arrange: seedTagged);
      await search(tester, 'HEALTH');
      expect(find.text('Run a marathon'), findsOneWidget);
      expect(find.text('Cook weekly'), findsOneWidget);
      expect(find.text('Read books'), findsNothing);
      await app.close();
    });

    testWidgets(
      'the sheet offers sort, favorites only, tags, Show N and Clear all',
      (tester) async {
        final app = await openList(tester, arrange: seedTagged);
        await openSheet(app);
        for (final text in [
          '// Sort by',
          'Title',
          'Created',
          'Updated',
          'Target date',
          'Favorites only',
          '// Area',
          '// Tags',
          '#health',
          '#home',
          '#learning',
          '#travel',
          'Show 3',
        ]) {
          expect(find.text(text), findsOneWidget);
        }
        expect(
          find.descendant(
            of: find.byType(BottomSheet),
            matching: find.text('Planned'),
          ),
          findsNothing,
        );
        expect(
          find.descendant(
            of: find.byType(BottomSheet),
            matching: find.widgetWithText(FilterChip, 'Personal'),
          ),
          findsOneWidget,
        );
        await app.close();
      },
    );

    testWidgets('dismissing the sheet changes nothing', (tester) async {
      final app = await openList(tester, arrange: seedTagged);
      await openSheet(app);
      await app.tapText('Favorites only');
      expect(find.text('Show 1'), findsOneWidget);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(find.text('Filter and sort'), findsOneWidget);
      expect(find.byType(InputChip), findsNothing);
      expect(find.text('Cook weekly'), findsOneWidget);
      await app.close();
    });

    testWidgets('Show N applies the chosen tags', (tester) async {
      final app = await openList(tester, arrange: seedTagged);
      await openSheet(app);
      await app.tapText('#home');
      await app.tapText('Show 1');
      expect(find.text('Filter and sort (1)'), findsOneWidget);
      expect(find.widgetWithText(InputChip, '#home'), findsOneWidget);
      expect(find.text('Cook weekly'), findsOneWidget);
      expect(find.text('Run a marathon'), findsNothing);
      await app.close();
    });

    testWidgets('the sheet Clear all resets its choices', (tester) async {
      final app = await openList(tester, arrange: seedTagged);
      await openSheet(app);
      await app.tapText('Favorites only');
      await app.tapText('#home');
      expect(find.text('Show 0'), findsOneWidget);
      await app.tap(find.widgetWithText(TextButton, 'Clear all').last);
      expect(find.text('Show 3'), findsOneWidget);
      await app.close();
    });

    testWidgets('target date sort puts goals without a date last', (
      tester,
    ) async {
      final app = await openList(tester, arrange: seedTagged);
      await openSheet(app);
      await app.tapText('Target date');
      await app.tapText('Show 3');
      expect(
        find.widgetWithText(InputChip, 'Sort by: Target date · Ascending'),
        findsOneWidget,
      );
      expect(
        topOf(tester, 'Cook weekly'),
        lessThan(topOf(tester, 'Run a marathon')),
      );
      expect(
        topOf(tester, 'Run a marathon'),
        lessThan(topOf(tester, 'Read books')),
      );
      await app.close();
    });

    testWidgets('each chip removes its own filter', (tester) async {
      final app = await openList(tester, arrange: seedTagged);
      await openSheet(app);
      await app.tapText('Favorites only');
      await app.tapText('#learning');
      await app.tapText('Show 1');
      expect(find.text('Filter and sort (2)'), findsOneWidget);
      await app.tap(
        find.descendant(
          of: find.widgetWithText(InputChip, 'Favorites only'),
          matching: find.byTooltip('Remove filter'),
        ),
      );
      expect(find.text('Filter and sort (1)'), findsOneWidget);
      expect(find.widgetWithText(InputChip, 'Favorites only'), findsNothing);
      expect(find.widgetWithText(InputChip, '#learning'), findsOneWidget);
      await app.close();
    });

    testWidgets('the chip row Clear all keeps the search', (tester) async {
      final app = await openList(tester, arrange: seedTagged);
      await search(tester, 'o');
      await openSheet(app);
      await app.tapText('Favorites only');
      await app.tapText('Show 1');
      await app.tap(find.widgetWithText(TextButton, 'Clear all'));
      expect(find.byType(InputChip), findsNothing);
      expect(find.text('Filter and sort'), findsOneWidget);
      expect(searchText(tester), equals('o'));
      await app.close();
    });

    testWidgets('No matches offers Clear all that also clears the search', (
      tester,
    ) async {
      final app = await openList(tester, arrange: seedTagged);
      await search(tester, 'zzz');
      expect(find.text('No matches'), findsOneWidget);
      expect(
        find.text(
          'Nothing in this list matches those filters. Try fewer filters or a shorter word.',
        ),
        findsOneWidget,
      );
      await app.tap(find.widgetWithText(OutlinedButton, 'Clear all'));
      expect(find.text('Run a marathon'), findsOneWidget);
      expect(searchText(tester), equals(''));
      await app.close();
    });

    testWidgets('an empty tab with a search shows the tab-empty state', (
      tester,
    ) async {
      final app = await openList(tester, arrange: seedTagged);
      await search(tester, 'run');
      await app.tap(tab('Abandoned'));
      expect(find.text(l10n.goalsTabSummary('Abandoned', 0)), findsOneWidget);
      expect(find.text('No matches'), findsNothing);
      await app.close();
    });

    testWidgets('switching tabs keeps the search and the counts ignore it', (
      tester,
    ) async {
      final app = await openList(tester, arrange: seedTagged);
      await search(tester, 'trip');
      expect(find.text('No matches'), findsOneWidget);
      expect(tab('3'), findsOneWidget);
      await app.tap(tab('Planned'));
      expect(find.text('Plan a trip'), findsOneWidget);
      expect(searchText(tester), equals('trip'));
      await app.close();
    });

    testWidgets(
      'opening Goals again from Home resets search and filters but keeps the sort',
      (tester) async {
        final app = await openList(tester, arrange: seedTagged);
        await search(tester, 'run');
        await openSheet(app);
        await app.tapText('Title');
        await app.tapText('Show 1');
        await go(tester, AppRoutes.home);
        await app.tap(find.byType(HomeGoalsRow));
        expect(searchText(tester), equals(''));
        expect(find.byType(InputChip), findsOneWidget);
        expect(
          find.widgetWithText(InputChip, 'Sort by: Title · Ascending'),
          findsOneWidget,
        );
        expect(find.text('Read books'), findsOneWidget);
        await app.close();
      },
    );

    testWidgets('detail Back keeps the tab, search and sort', (tester) async {
      final app = await openList(tester, arrange: seedTagged);
      await search(tester, 'run');
      await openSheet(app);
      await app.tapText('Title');
      await app.tapText('Show 1');
      await app.tapText('Run a marathon');
      await app.tap(find.byType(BackButton));
      expect(searchText(tester), equals('run'));
      expect(
        find.widgetWithText(InputChip, 'Sort by: Title · Ascending'),
        findsOneWidget,
      );
      await app.close();
    });
  });
}
