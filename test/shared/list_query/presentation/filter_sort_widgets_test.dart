import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';
import 'package:my_hub/shared/list_query/domain/entities/list_filters.dart';
import 'package:my_hub/shared/list_query/domain/entities/list_sort.dart';
import 'package:my_hub/shared/list_query/presentation/widgets/active_filter_chips.dart';
import 'package:my_hub/shared/list_query/presentation/widgets/filter_sort_button.dart';
import 'package:my_hub/shared/list_query/presentation/widgets/filter_sort_config.dart';
import 'package:my_hub/shared/list_query/presentation/widgets/list_no_matches.dart';
import 'package:my_hub/shared/list_query/presentation/widgets/list_search_field.dart';

import '../../../support/widget_host.dart';

FilterSortConfig config(AppLocalizations l10n) => FilterSortConfig(
  sortFields: SortField.values,
  fieldLabel: (field) => switch (field) {
    SortField.title => l10n.sortFieldTitle,
    SortField.created => l10n.sortFieldCreated,
    SortField.updated => l10n.sortFieldUpdated,
    SortField.date => l10n.sortFieldExpiry,
  },
  ownLabel: l10n.filterGroupStatus,
  ownOptions: [
    FilterOption('active', l10n.statusActive),
    FilterOption('expired', l10n.statusExpired),
  ],
);

void main() {
  for (final language in ['en', 'ar']) {
    final l10n = lookupAppLocalizations(Locale(language));

    group('sheet in $language', () {
      late ListFilters applied;
      late List<ListFilters> counted;

      Future<void> openSheet(
        WidgetTester tester, {
        ListFilters filters = const ListFilters(),
      }) async {
        applied = filters;
        counted = [];
        await pumpLocalized(
          tester,
          FilterSortButton(
            config: config(l10n),
            filters: filters,
            tags: const ['aws', 'work'],
            countFor: (chosen) {
              counted.add(chosen);
              return chosen.activeCount + 10;
            },
            onApplied: (chosen) => applied = chosen,
          ),
          language: language,
        );
        await tester.tap(find.byType(FilterSortButton));
        await tester.pumpAndSettle();
      }

      testWidgets('offers sort fields, favorites, own options and tags', (
        tester,
      ) async {
        await openSheet(tester);

        for (final text in [
          l10n.listSortBy,
          l10n.sortFieldTitle,
          l10n.sortFieldCreated,
          l10n.sortFieldUpdated,
          l10n.sortFieldExpiry,
          l10n.listFavoritesOnly,
          l10n.filterGroupStatus,
          l10n.statusActive,
          l10n.statusExpired,
          l10n.fieldTags,
          '#aws',
          '#work',
        ]) {
          expect(find.textContaining(text), findsWidgets, reason: text);
        }
        expect(find.text(l10n.sortAscending), findsNothing);
      });

      testWidgets(
        'a title starts A to Z and a newest-first field starts descending',
        (tester) async {
          await openSheet(tester);

          await tester.tap(find.text(l10n.sortFieldTitle));
          await tester.pumpAndSettle();
          bool isChosen(String label) => tester
              .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, label))
              .selected;
          expect(isChosen(l10n.sortAscending), isTrue);
          expect(isChosen(l10n.sortDescending), isFalse);
        },
      );

      testWidgets('updated starts descending', (tester) async {
        await openSheet(tester);

        await tester.tap(find.text(l10n.sortFieldUpdated));
        await tester.pumpAndSettle();

        expect(
          tester
              .widget<ChoiceChip>(
                find.widgetWithText(ChoiceChip, l10n.sortDescending),
              )
              .selected,
          isTrue,
        );
      });

      testWidgets('switching field keeps the chosen direction', (tester) async {
        await openSheet(tester);
        await tester.tap(find.text(l10n.sortFieldUpdated));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l10n.sortAscending));
        await tester.pumpAndSettle();

        await tester.tap(find.text(l10n.sortFieldTitle));
        await tester.pumpAndSettle();

        expect(
          tester
              .widget<ChoiceChip>(
                find.widgetWithText(ChoiceChip, l10n.sortAscending),
              )
              .selected,
          isTrue,
        );
      });

      testWidgets('Show N applies title, direction, own option and tag', (
        tester,
      ) async {
        await openSheet(tester);

        await tester.tap(find.text(l10n.sortFieldTitle));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l10n.sortDescending));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l10n.statusExpired));
        await tester.pumpAndSettle();
        await tester.tap(find.text('#work'));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l10n.listShowCount(13)));
        await tester.pumpAndSettle();

        expect(
          applied,
          const ListFilters(
            tags: {'work'},
            own: {'expired'},
            sort: ListSort(SortField.title, SortDirection.descending),
          ),
        );
      });

      testWidgets('Show N counts what the draft would show', (tester) async {
        await openSheet(tester);

        await tester.tap(find.text(l10n.listFavoritesOnly));
        await tester.pumpAndSettle();

        expect(counted.last.favoritesOnly, isTrue);
        expect(find.text(l10n.listShowCount(11)), findsOneWidget);
      });

      testWidgets('Clear all is off until something is chosen, then resets', (
        tester,
      ) async {
        await openSheet(tester);
        expect(
          tester
              .widget<TextButton>(
                find.widgetWithText(TextButton, l10n.listClearAll),
              )
              .onPressed,
          isNull,
        );

        await tester.tap(find.text(l10n.listFavoritesOnly));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(TextButton, l10n.listClearAll));
        await tester.pumpAndSettle();

        expect(find.text(l10n.listShowCount(10)), findsOneWidget);
      });

      testWidgets('dismissing the sheet applies nothing', (tester) async {
        await openSheet(tester);
        await tester.tap(find.text(l10n.listFavoritesOnly));
        await tester.pumpAndSettle();

        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();

        expect(applied, const ListFilters());
      });

      testWidgets('the button shows how many filters are on', (tester) async {
        await openSheet(
          tester,
          filters: const ListFilters(favoritesOnly: true, tags: {'aws'}),
        );
        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();

        expect(find.text(l10n.listFilterSortCount(2)), findsOneWidget);
      });
    });

    group('chips in $language', () {
      testWidgets('show each active filter and remove only that one', (
        tester,
      ) async {
        final changes = <ListFilters>[];
        var cleared = 0;
        const filters = ListFilters(
          favoritesOnly: true,
          tags: {'aws'},
          own: {'expired'},
          sort: ListSort(SortField.title, SortDirection.ascending),
        );
        await pumpLocalized(
          tester,
          ActiveFilterChips(
            config: config(l10n),
            filters: filters,
            onChanged: changes.add,
            onClearAll: () => cleared++,
          ),
          language: language,
        );

        expect(
          find.widgetWithText(InputChip, l10n.listFavoritesOnly),
          findsOneWidget,
        );
        expect(
          find.widgetWithText(InputChip, l10n.statusExpired),
          findsOneWidget,
        );
        expect(find.widgetWithText(InputChip, '#aws'), findsOneWidget);
        expect(
          find.widgetWithText(
            InputChip,
            l10n.listSortChip('${l10n.sortFieldTitle} · ${l10n.sortAscending}'),
          ),
          findsOneWidget,
        );

        await tester.tap(find.byTooltip(l10n.listRemoveFilter).at(1));
        await tester.pump();
        expect(changes.last.own, isEmpty);
        expect(changes.last.favoritesOnly, isTrue);
        expect(changes.last.tags, {'aws'});

        await tester.tap(find.text(l10n.listClearAll));
        expect(cleared, 1);
      });
    });
  }

  testWidgets('ListSearchField reports typing', (tester) async {
    final typed = <String>[];
    await pumpLocalized(
      tester,
      ListSearchField(text: '', onChanged: typed.add),
    );

    await tester.enterText(find.byType(TextField), 'abc');

    expect(typed, ['abc']);
  });

  testWidgets('ListSearchField follows the list when its search is cleared', (
    tester,
  ) async {
    final host = ValueNotifier('abc');
    addTearDown(host.dispose);
    await pumpLocalized(
      tester,
      ValueListenableBuilder<String>(
        valueListenable: host,
        builder: (_, text, _) => ListSearchField(text: text, onChanged: (_) {}),
      ),
    );
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      'abc',
    );

    host.value = '';
    await tester.pump();

    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      '',
    );
  });

  testWidgets('ListNoMatches says so and offers Clear all', (tester) async {
    var cleared = 0;
    await pumpLocalized(tester, ListNoMatches(onClearAll: () => cleared++));

    expect(find.text('No matches'), findsOneWidget);
    await tester.tap(find.text('Clear all'));

    expect(cleared, 1);
  });
}
