import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/home/presentation/widgets/home_certificates_row.dart';
import 'package:my_hub/features/home/presentation/widgets/home_goals_row.dart';
import 'package:my_hub/features/home/presentation/widgets/home_notes_row.dart';
import 'package:my_hub/features/home/presentation/widgets/home_search_row.dart';
import 'package:my_hub/features/notes/domain/entities/note_type.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/entry_ref.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/entry_type.dart';
import 'package:my_hub/shared/entry_catalog/domain/entities/indexed_entry.dart';
import 'package:my_hub/shared/recycle_bin/domain/entities/deleted_entry.dart';
import 'package:my_hub/shared/widgets/tag_pill.dart';

import '../support/app_harness.dart';
import '../support/certificate_fakes.dart';
import '../support/fakes.dart';
import '../support/goal_fakes.dart';
import '../support/note_fakes.dart';

/// The screens of Search, Recently Deleted and Backup on a small phone with
/// large text, in both languages and both themes. A clipped or overflowing
/// layout fails the test.
void main() {
  for (final language in ['en', 'ar']) {
    for (final brightness in Brightness.values) {
      for (final textScale in [1.0, 2.0]) {
        final name = '$language ${brightness.name} text x$textScale';
        final l10n = lookupAppLocalizations(Locale(language));

        void useDevice(WidgetTester tester) {
          tester.view.physicalSize = const Size(320, 568);
          tester.view.devicePixelRatio = 1;
          tester.platformDispatcher
            ..localesTestValue = [Locale(language)]
            ..platformBrightnessTestValue = brightness
            ..textScaleFactorTestValue = textScale;
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearAllTestValues);
        }

        IndexedEntry entry(
          EntryType type,
          int id,
          String title, {
          bool favorite = false,
        }) => IndexedEntry(
          ref: EntryRef(type, id),
          title: title,
          preview:
              'A rather long preview line that has to be cut somewhere ' * 3,
          tags: const ['a rather long tag name here', 'cloud', 'three', 'four'],
          isFavorite: favorite,
          createdAt: DateTime(2026),
          updatedAt: DateTime(2026, 1, id),
        );

        testWidgets('search, tag results and Home favorites fit: $name', (
          tester,
        ) async {
          useDevice(tester);
          seedFinishedOwner();
          final app = AppHarness(tester);
          const longTitle = 'A very long title that goes on and on and on ';
          app.entryCatalog.entries.addAll([
            entry(EntryType.certificate, 1, longTitle * 2, favorite: true),
            entry(EntryType.note, 2, 'أَحْمَد $longTitle', favorite: true),
            entry(EntryType.goal, 3, longTitle, favorite: true),
          ]);
          await app.launch();
          expect(find.text('// ${l10n.favoritesTitle}'), findsOneWidget);

          await app.tap(find.byType(HomeSearchRow));
          expect(find.text(l10n.searchHintTitle), findsOneWidget);
          await tester.enterText(find.byType(TextField), 'long');
          await tester.pumpAndSettle();
          expect(find.textContaining(' · 1'), findsWidgets);
          await tester.enterText(find.byType(TextField), 'zzz');
          await tester.pumpAndSettle();
          expect(find.text(l10n.listNoMatchesTitle), findsOneWidget);

          await tester.enterText(find.byType(TextField), 'long');
          await tester.pumpAndSettle();
          await app.tap(find.byType(TagPill).first);
          expect(find.text('#a rather long tag name here'), findsOneWidget);
          await app.close();
        });

        testWidgets('filter and sort sheets and chips fit: $name', (
          tester,
        ) async {
          useDevice(tester);
          seedFinishedOwner();
          final app = AppHarness(tester);
          app.certificates.items.add(
            aCertificate(
              title: 'A very long certificate title ' * 2,
              tags: ['a rather long tag name here', 'cloud'],
              isFavorite: true,
            ),
          );
          app.notes.items.add(
            aNote(
              title: 'A very long note title ' * 2,
              type: NoteType.work,
              tags: ['a rather long tag name here', 'cloud'],
            ),
          );
          app.goals.items.add(
            aGoal(
              title: 'A very long goal title ' * 2,
              area: 'An area with a rather long name indeed',
              tags: ['a rather long tag name here', 'cloud'],
            ),
          );
          await app.launch();

          for (final row in [HomeCertificatesRow, HomeNotesRow, HomeGoalsRow]) {
            await app.tap(find.byType(row));
            await app.tap(find.textContaining(l10n.listFilterSort));
            await app.tapText(l10n.sortFieldTitle);
            await app.tapText(l10n.sortDescending);
            await app.tap(
              find.descendant(
                of: find.byType(BottomSheet),
                matching: find.byType(FilledButton),
              ),
            );
            expect(find.byType(InputChip), findsWidgets);
            await app.tap(find.byType(BackButton));
          }
          await app.close();
        });

        testWidgets('Recently Deleted fits: $name', (tester) async {
          useDevice(tester);
          seedFinishedOwner();
          final app = AppHarness(tester);
          app.recycleBin.entries.addAll([
            DeletedEntry(
              ref: const EntryRef(EntryType.certificate, 1),
              title: 'A very long deleted certificate title ' * 3,
              deletedAt: DateTime(2026, 12, 4),
            ),
            DeletedEntry(
              ref: const EntryRef(EntryType.note, 2),
              title: 'مذكرة محذوفة بعنوان طويل جدا ' * 3,
              deletedAt: DateTime(2026, 12, 3),
            ),
          ]);
          await app.launch();
          await app.tapText(l10n.tabSettings);
          await app.tapText(l10n.recentlyDeletedTitle);
          expect(find.text(l10n.restoreAction), findsWidgets);

          await app.tap(find.text(l10n.purgeAction).first);
          expect(find.text(l10n.purgeTitle), findsOneWidget);
          await app.tapText(l10n.cancel);

          app.recycleBin.restoreFailure = FailureKind.actionFailed;
          await app.tap(find.text(l10n.restoreAction).first);
          expect(find.text(l10n.recentlyDeletedFailed), findsOneWidget);
          await app.close();
        });

        testWidgets('Backup, export and restore fit: $name', (tester) async {
          useDevice(tester);
          seedFinishedOwner();
          final app = AppHarness(tester);
          await app.launch();
          await app.tapText(l10n.tabSettings);
          await app.tapText(l10n.settingsBackupRow);
          expect(find.text(l10n.backupIntro), findsOneWidget);

          await app.tapText(l10n.backupExport);
          await tester.enterText(find.byType(TextField).at(0), 'short');
          await tester.pump();
          expect(find.text(l10n.passwordTooShort), findsOneWidget);
          await tester.enterText(find.byType(TextField).at(0), 'long enough');
          await tester.enterText(find.byType(TextField).at(1), 'long enougX');
          await tester.pump();
          expect(find.text(l10n.passwordsDiffer), findsOneWidget);
          await app.tap(find.byType(BackButton));

          await app.tapText(l10n.backupRestore);
          await app.tap(find.widgetWithText(FilledButton, l10n.restorePick));
          await tester.enterText(find.byType(TextField), 'wrong');
          await tester.pump();
          await app.tap(find.widgetWithText(FilledButton, l10n.restoreOpen));
          expect(find.text(l10n.restoreWrongPassword), findsOneWidget);
          await tester.enterText(find.byType(TextField), 'correct password');
          await tester.pump();
          await app.tap(find.widgetWithText(FilledButton, l10n.restoreOpen));
          await app.tapText(l10n.restoreReplace);
          expect(find.text(l10n.replaceBody), findsOneWidget);
          await app.tap(find.widgetWithText(FilledButton, l10n.replaceConfirm));
          expect(find.text(l10n.restoreDoneTitle), findsOneWidget);
          await app.close();
        });
      }
    }
  }
}
