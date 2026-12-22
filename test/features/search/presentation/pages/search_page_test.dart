import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:my_hub/features/search/presentation/bloc/search_cubit.dart';
import 'package:my_hub/features/search/presentation/pages/search_page.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';
import 'package:my_hub/navigation/app_routes.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/entry_ref.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/entry_type.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/indexed_entry.dart';
import 'package:my_hub/shared/entry_catalog/domain/usecases/search_entries.dart';
import 'package:my_hub/shared/entry_catalog/domain/usecases/watch_entry_index.dart';
import 'package:my_hub/utils/style/theme/app_theme.dart';

import '../../../../support/fake_entry_catalog.dart';

IndexedEntry entry(int id, String title, EntryType type, {String? preview}) =>
    IndexedEntry(
      ref: EntryRef(type, id),
      title: title,
      preview: preview ?? '',
      tags: const [],
      isFavorite: false,
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
    );

void main() {
  late FakeEntryCatalog catalog;
  late SearchCubit cubit;

  setUp(() {
    catalog = FakeEntryCatalog()
      ..entries.addAll([
        entry(1, 'Reading list', EntryType.note, preview: 'Books to read'),
        entry(2, 'Read 24 books', EntryType.goal),
        entry(3, 'أَحْمَد', EntryType.certificate),
      ]);
    cubit = SearchCubit(
      watchIndex: WatchEntryIndex(catalog),
      searchEntries: const SearchEntries(),
    );
    addTearDown(cubit.close);
  });

  Future<GoRouter> pump(
    WidgetTester tester, {
    String language = 'en',
    bool isDark = false,
    double width = 390,
    double textScale = 1,
  }) async {
    tester.view.physicalSize = Size(width, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await cubit.load();
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(path: '/', builder: (_, _) => const Text('home')),
        GoRoute(
          path: AppRoutes.search,
          builder: (_, _) =>
              BlocProvider.value(value: cubit, child: const SearchPage()),
        ),
        GoRoute(
          path: '/goals/:id',
          builder: (_, state) => Text('goal ${state.pathParameters['id']}'),
        ),
        GoRoute(
          path: '/notes/:id',
          builder: (_, state) => Text('note ${state.pathParameters['id']}'),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(
          size: Size(width, 844),
          textScaler: TextScaler.linear(textScale),
        ),
        child: MaterialApp.router(
          routerConfig: router,
          locale: Locale(language),
          theme: isDark ? AppTheme.dark : AppTheme.light,
          builder: AppTheme.localized,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    router.push(AppRoutes.search);
    await tester.pumpAndSettle();
    return router;
  }

  for (final language in ['en', 'ar']) {
    for (final isDark in [false, true]) {
      group('$language ${isDark ? 'dark' : 'light'}', () {
        testWidgets('shows the hint before typing', (tester) async {
          await pump(tester, language: language, isDark: isDark);

          final l10n = lookupAppLocalizations(Locale(language));
          expect(find.text(l10n.searchHintTitle), findsOneWidget);
          expect(find.text(l10n.searchHintBody), findsOneWidget);
        });

        testWidgets('typing 2 characters shows grouped, highlighted results', (
          tester,
        ) async {
          await pump(tester, language: language, isDark: isDark);
          final l10n = lookupAppLocalizations(Locale(language));

          await tester.enterText(find.byType(TextField), 're');
          await tester.pumpAndSettle();

          expect(find.text('${l10n.notesTitle} · 1'), findsOneWidget);
          expect(find.text('${l10n.goalsTitle} · 1'), findsOneWidget);
          expect(find.text('Reading list', findRichText: true), findsOneWidget);
          expect(find.text(l10n.searchHintTitle), findsNothing);
        });

        testWidgets('shows "No matches" with "Try a different word."', (
          tester,
        ) async {
          await pump(tester, language: language, isDark: isDark);
          final l10n = lookupAppLocalizations(Locale(language));

          await tester.enterText(find.byType(TextField), 'zzz');
          await tester.pumpAndSettle();

          expect(find.text(l10n.listNoMatchesTitle), findsOneWidget);
          expect(find.text(l10n.searchNoMatchesBody), findsOneWidget);
        });
      });
    }
  }

  testWidgets('English copy is the story wording', (tester) async {
    await pump(tester);

    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();

    expect(find.text('No matches'), findsOneWidget);
    expect(find.text('Try a different word.'), findsOneWidget);
  });

  testWidgets('Arabic search ignores tashkeel and alef forms', (tester) async {
    await pump(tester, language: 'ar');

    await tester.enterText(find.byType(TextField), 'احمد');
    await tester.pumpAndSettle();

    expect(find.text('أَحْمَد', findRichText: true), findsOneWidget);
  });

  testWidgets('a result opens its detail and Back keeps the text', (
    tester,
  ) async {
    await pump(tester);
    await tester.enterText(find.byType(TextField), 'read 24');
    await tester.pumpAndSettle();

    await tester.tap(find.text('Read 24 books', findRichText: true));
    await tester.pumpAndSettle();
    expect(find.text('goal 2'), findsOneWidget);

    tester.state<NavigatorState>(find.byType(Navigator).last).pop();
    await tester.pumpAndSettle();

    expect(find.text('Read 24 books', findRichText: true), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      'read 24',
    );
  });

  testWidgets('the clear button brings the hint back', (tester) async {
    await pump(tester);
    await tester.enterText(find.byType(TextField), 'read');
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();

    expect(find.text('Search across everything'), findsOneWidget);
  });

  testWidgets('an unreadable index shows the read error, not "No matches"', (
    tester,
  ) async {
    catalog.isUnreadable = true;
    await pump(tester);
    await tester.enterText(find.byType(TextField), 'read');
    await tester.pumpAndSettle();

    expect(find.text('Could not open your memories'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
    expect(find.text('No matches'), findsNothing);
  });

  testWidgets('Try again reads the index again', (tester) async {
    catalog.isUnreadable = true;
    await pump(tester);
    await tester.enterText(find.byType(TextField), 'read');
    await tester.pumpAndSettle();
    catalog.isUnreadable = false;

    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.text('Notes · 1'), findsOneWidget);
  });

  testWidgets('fits a 320 px screen with large text', (tester) async {
    await pump(tester, width: 320, textScale: 2);
    await tester.enterText(find.byType(TextField), 're');
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
