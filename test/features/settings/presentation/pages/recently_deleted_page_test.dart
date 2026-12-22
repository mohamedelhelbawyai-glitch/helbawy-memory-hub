import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/settings/presentation/bloc/recently_deleted_cubit.dart';
import 'package:my_hub/features/settings/presentation/pages/recently_deleted_page.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/entry_ref.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/entry_type.dart';
import 'package:my_hub/shared/recycle_bin/domain/entities/deleted_entry.dart';
import 'package:my_hub/shared/recycle_bin/domain/usecases/delete_entry_permanently.dart';
import 'package:my_hub/shared/recycle_bin/domain/usecases/load_deleted_entries.dart';
import 'package:my_hub/shared/recycle_bin/domain/usecases/restore_deleted_entry.dart';
import 'package:my_hub/shared/recycle_bin/domain/usecases/watch_deleted_entries.dart';
import 'package:my_hub/utils/style/theme/app_theme.dart';

import '../../../../support/fake_recycle_bin.dart';
import '../../../../support/fakes.dart';

void main() {
  late FakeRecycleBin bin;
  late RecentlyDeletedCubit cubit;

  DeletedEntry deleted(EntryType type, int id, String title, int day) =>
      DeletedEntry(
        ref: EntryRef(type, id),
        title: title,
        deletedAt: DateTime(2026, 12, day, 9),
      );

  setUp(() {
    bin = FakeRecycleBin()
      ..entries.addAll([
        deleted(EntryType.note, 1, 'Idea', 5),
        deleted(EntryType.goal, 2, 'Read 24 books', 4),
        deleted(EntryType.certificate, 3, 'Cloud', 1),
      ]);
    cubit = RecentlyDeletedCubit(
      loadDeleted: LoadDeletedEntries(bin),
      watchDeleted: WatchDeletedEntries(bin),
      restoreEntry: RestoreDeletedEntry(bin),
      deleteEntry: DeleteEntryPermanently(bin),
      clock: TestClock().call,
    );
    addTearDown(cubit.close);
  });

  Future<void> pump(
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
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => BlocProvider.value(
            value: cubit,
            child: const RecentlyDeletedPage(),
          ),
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
    await tester.pumpAndSettle();
  }

  for (final language in ['en', 'ar']) {
    for (final isDark in [false, true]) {
      testWidgets('$language ${isDark ? 'dark' : 'light'}: rows show type '
          'and days left with both actions', (tester) async {
        await pump(tester, language: language, isDark: isDark);
        final l10n = lookupAppLocalizations(Locale(language));

        expect(find.text(l10n.recentlyDeletedDescription), findsOneWidget);
        expect(find.text('Idea'), findsOneWidget);
        expect(
          find.text('${l10n.entryTypeNote} · ${l10n.deletedDaysLeft(30)}'),
          findsOneWidget,
        );
        expect(find.text(l10n.restoreAction), findsNWidgets(3));
        expect(find.text(l10n.purgeAction), findsNWidgets(3));
      });
    }
  }

  testWidgets('English wording of the last day is "1 day left"', (
    tester,
  ) async {
    bin.entries
      ..clear()
      ..add(deleted(EntryType.note, 1, 'Old', 1));
    cubit = RecentlyDeletedCubit(
      loadDeleted: LoadDeletedEntries(bin),
      watchDeleted: WatchDeletedEntries(bin),
      restoreEntry: RestoreDeletedEntry(bin),
      deleteEntry: DeleteEntryPermanently(bin),
      clock: () => DateTime(2026, 12, 31),
    );
    addTearDown(cubit.close);

    await pump(tester);

    expect(find.text('Note · 1 day left'), findsOneWidget);
  });

  testWidgets('shows the empty state when nothing is deleted', (tester) async {
    bin.entries.clear();

    await pump(tester);

    expect(find.text('Nothing deleted'), findsOneWidget);
    expect(
      find.text(
        'Items you delete wait here for 30 days before they are gone for good.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('an unreadable list shows the read error', (tester) async {
    bin.isUnreadable = true;

    await pump(tester);

    expect(find.text('Could not open your memories'), findsOneWidget);
    expect(find.text('Nothing deleted'), findsNothing);
  });

  testWidgets('Restore removes the row and confirms', (tester) async {
    await pump(tester);

    await tester.tap(find.text('Restore').first);
    await tester.pumpAndSettle();

    expect(bin.restored, [const EntryRef(EntryType.note, 1)]);
    expect(find.text('Idea'), findsNothing);
    expect(find.text('restored'), findsOneWidget);
    expect(find.text('The item is back in your list.'), findsOneWidget);
  });

  testWidgets('Delete permanently asks first; Cancel changes nothing', (
    tester,
  ) async {
    await pump(tester);

    await tester.tap(find.text('Delete permanently').first);
    await tester.pumpAndSettle();
    expect(find.text('Delete this for good?'), findsOneWidget);
    expect(
      find.text(
        'This item will be erased from this device. It cannot be restored.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(bin.erased, isEmpty);
    expect(find.text('Idea'), findsOneWidget);
  });

  testWidgets('confirming Delete permanently erases the entry', (tester) async {
    await pump(tester);

    await tester.tap(find.text('Delete permanently').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete permanently').last);
    await tester.pumpAndSettle();

    expect(bin.erased, [const EntryRef(EntryType.note, 1)]);
    expect(find.text('Idea'), findsNothing);
    expect(find.text('deleted_for_good'), findsOneWidget);
    expect(find.text('The item was erased from this device.'), findsOneWidget);
  });

  testWidgets('a failed Restore keeps the list and shows the banner', (
    tester,
  ) async {
    await pump(tester);
    bin.restoreFailure = FailureKind.actionFailed;

    await tester.tap(find.text('Restore').first);
    await tester.pumpAndSettle();

    expect(find.text('Could not do that. Try again.'), findsOneWidget);
    expect(find.text('Idea'), findsOneWidget);
    expect(find.text('restored'), findsNothing);
  });

  testWidgets('fits 320 px with large text', (tester) async {
    await pump(tester, width: 320, textScale: 2);

    expect(tester.takeException(), isNull);
  });
}
