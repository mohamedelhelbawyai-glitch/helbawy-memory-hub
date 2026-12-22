import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/settings/presentation/pages/backup_page.dart';
import 'package:my_hub/features/settings/presentation/pages/export_backup_page.dart';
import 'package:my_hub/features/settings/presentation/pages/restore_backup_page.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';
import 'package:my_hub/shared/backup/domain/entities/restore_mode.dart';
import 'package:my_hub/shared/widgets/layout/app_navigation_bar.dart';

import '../support/app_harness.dart';
import '../support/fakes.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  Future<AppHarness> openBackup(WidgetTester tester) async {
    seedFinishedOwner();
    final app = AppHarness(tester);
    await app.launch();
    await app.tapText(l10n.tabSettings);
    await app.tapText(l10n.settingsBackupRow);
    return app;
  }

  Future<void> type(WidgetTester tester, int field, String text) async {
    await tester.enterText(find.byType(TextField).at(field), text);
    await tester.pump();
  }

  Finder button(String label) => find.widgetWithText(FilledButton, label);

  group('Settings and the Backup page', () {
    testWidgets('Settings has Backup below Recently Deleted', (tester) async {
      seedFinishedOwner();
      final app = AppHarness(tester);
      await app.launch();

      await app.tapText(l10n.tabSettings);

      expect(find.text(l10n.settingsBackupRow), findsOneWidget);
      expect(find.text(l10n.settingsBackupHelp), findsOneWidget);
      expect(
        tester.getTopLeft(find.text(l10n.settingsBackupRow)).dy,
        greaterThan(tester.getTopLeft(find.text(l10n.recentlyDeletedTitle)).dy),
      );
      await app.close();
    });

    testWidgets('the row opens Backup with Export and Restore, tabs kept', (
      tester,
    ) async {
      final app = await openBackup(tester);

      expect(find.byType(BackupPage), findsOneWidget);
      expect(find.text(l10n.backupExport), findsOneWidget);
      expect(find.text(l10n.backupExportHelp), findsOneWidget);
      expect(find.text(l10n.backupRestore), findsOneWidget);
      expect(find.text(l10n.backupRestoreHelp), findsOneWidget);
      expect(find.byType(AppNavigationBar), findsOneWidget);
      await app.close();
    });
  });

  group('Export', () {
    Future<AppHarness> openExport(WidgetTester tester) async {
      final app = await openBackup(tester);
      await app.tapText(l10n.backupExport);
      return app;
    }

    testWidgets('opens without tabs, with both fields and the warning', (
      tester,
    ) async {
      final app = await openExport(tester);

      expect(find.byType(ExportBackupPage), findsOneWidget);
      expect(find.byType(AppNavigationBar), findsNothing);
      expect(find.text(l10n.fieldBackupPassword), findsOneWidget);
      expect(find.text(l10n.fieldBackupPasswordConfirm), findsOneWidget);
      expect(find.text(l10n.passwordNoRecovery), findsOneWidget);
      expect(button(l10n.exportCreate), findsOneWidget);
      expect(
        tester.widget<FilledButton>(button(l10n.exportCreate)).onPressed,
        isNull,
      );
      await app.close();
    });

    testWidgets('both password fields hide what is typed', (tester) async {
      final app = await openExport(tester);

      expect(
        tester
            .widgetList<TextField>(find.byType(TextField))
            .map((field) => field.obscureText),
        [true, true],
      );
      await app.close();
    });

    testWidgets('a short password and a mismatch say so and block Create', (
      tester,
    ) async {
      final app = await openExport(tester);

      await type(tester, 0, 'short');
      expect(find.text(l10n.passwordTooShort), findsOneWidget);
      expect(
        tester.widget<FilledButton>(button(l10n.exportCreate)).onPressed,
        isNull,
      );

      await type(tester, 0, 'long enough');
      await type(tester, 1, 'long enougX');
      expect(find.text(l10n.passwordTooShort), findsNothing);
      expect(find.text(l10n.passwordsDiffer), findsOneWidget);
      expect(
        tester.widget<FilledButton>(button(l10n.exportCreate)).onPressed,
        isNull,
      );
      expect(app.backup.exported, isEmpty);
      await app.close();
    });

    testWidgets('a valid password creates the file and opens the share sheet', (
      tester,
    ) async {
      final app = await openExport(tester);
      await type(tester, 0, 'long enough');
      await type(tester, 1, 'long enough');

      await app.tap(button(l10n.exportCreate));

      expect(app.backup.exported, ['long enough']);
      expect(app.backupSharing.shared, [app.backup.exportPath]);
      expect(find.text(l10n.exportDoneTitle), findsOneWidget);
      expect(find.text(l10n.exportDoneBody), findsOneWidget);

      await app.tap(button(l10n.restoreDone));
      expect(find.byType(BackupPage), findsOneWidget);
      await app.close();
    });

    testWidgets('while creating, the page cannot be left', (tester) async {
      final app = await openExport(tester);
      await type(tester, 0, 'long enough');
      await type(tester, 1, 'long enough');
      app.backup.holdExport = Completer<void>();

      await tester.tap(button(l10n.exportCreate));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text(l10n.exportCreating), findsOneWidget);

      await tester.pageBack();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(ExportBackupPage), findsOneWidget);

      app.backup.holdExport!.complete();
      await tester.pumpAndSettle();
      expect(find.text(l10n.exportDoneTitle), findsOneWidget);
      await app.close();
    });

    testWidgets('a failure says so and Try again starts over', (tester) async {
      final app = await openExport(tester);
      app.backup.exportFailure = FailureKind.backupFailed;
      await type(tester, 0, 'long enough');
      await type(tester, 1, 'long enough');
      await app.tap(button(l10n.exportCreate));

      expect(find.text(l10n.exportFailed), findsOneWidget);

      await app.tap(button(l10n.retry));
      expect(find.text(l10n.fieldBackupPassword), findsOneWidget);
      await app.close();
    });

    testWidgets('out of storage says so', (tester) async {
      final app = await openExport(tester);
      app.backup.exportFailure = FailureKind.storageFull;
      await type(tester, 0, 'long enough');
      await type(tester, 1, 'long enough');

      await app.tap(button(l10n.exportCreate));

      expect(find.text(l10n.storageFullBody), findsOneWidget);
      await app.close();
    });
  });

  group('Restore', () {
    Future<AppHarness> openRestore(WidgetTester tester) async {
      final app = await openBackup(tester);
      await app.tapText(l10n.backupRestore);
      return app;
    }

    Future<AppHarness> openAfterPicking(WidgetTester tester) async {
      final app = await openRestore(tester);
      await app.tap(button(l10n.restorePick));
      return app;
    }

    Future<AppHarness> opened(WidgetTester tester) async {
      final app = await openAfterPicking(tester);
      await type(tester, 0, 'correct password');
      await app.tap(button(l10n.restoreOpen));
      return app;
    }

    testWidgets('opens without tabs and offers to choose a file', (
      tester,
    ) async {
      final app = await openRestore(tester);

      expect(find.byType(RestoreBackupPage), findsOneWidget);
      expect(find.byType(AppNavigationBar), findsNothing);
      expect(find.text(l10n.restoreIntro), findsOneWidget);
      expect(button(l10n.restorePick), findsOneWidget);
      await app.close();
    });

    testWidgets('closing the picker changes nothing', (tester) async {
      final app = await openRestore(tester);
      app.backupFilePicker.path = null;

      await app.tap(button(l10n.restorePick));

      expect(find.text(l10n.restoreIntro), findsOneWidget);
      await app.close();
    });

    testWidgets('asks for the password, which is hidden and needed', (
      tester,
    ) async {
      final app = await openAfterPicking(tester);

      expect(find.text(l10n.restorePasswordPrompt), findsOneWidget);
      expect(
        tester.widget<TextField>(find.byType(TextField)).obscureText,
        isTrue,
      );
      expect(
        tester.widget<FilledButton>(button(l10n.restoreOpen)).onPressed,
        isNull,
      );
      await app.close();
    });

    testWidgets('a wrong password says so and can be tried again', (
      tester,
    ) async {
      final app = await openAfterPicking(tester);
      await type(tester, 0, 'wrong');
      await app.tap(button(l10n.restoreOpen));

      expect(find.text(l10n.restoreWrongPassword), findsOneWidget);

      await type(tester, 0, 'correct password');
      await app.tap(button(l10n.restoreOpen));

      expect(find.text(l10n.restoreChoose), findsOneWidget);
      expect(app.backup.opened, hasLength(2));
      await app.close();
    });

    testWidgets('an opened backup shows what it holds and both modes', (
      tester,
    ) async {
      final app = await opened(tester);

      expect(find.textContaining('6 entries and'), findsOneWidget);
      expect(find.textContaining('4 attachments'), findsOneWidget);
      expect(find.text(l10n.restoreReplace), findsOneWidget);
      expect(find.text(l10n.restoreReplaceHelp), findsOneWidget);
      expect(find.text(l10n.restoreMerge), findsOneWidget);
      expect(find.text(l10n.restoreMergeHelp), findsOneWidget);
      await app.close();
    });

    testWidgets('Merge restores at once and shows the summary', (tester) async {
      final app = await opened(tester);

      await app.tapText(l10n.restoreMerge);

      expect(app.backup.applied.single.$2, isA<MergeEntries>());
      expect(find.text(l10n.restoreDoneTitle), findsOneWidget);
      expect(find.text('1 Certificates restored'), findsOneWidget);
      expect(find.text('2 Notes restored'), findsOneWidget);
      expect(find.text('3 Goals restored'), findsOneWidget);
      expect(find.text('4 attachments'), findsOneWidget);
      expect(
        find.text('1 entry was already on this device and not added again'),
        findsOneWidget,
      );
      await app.close();
    });

    testWidgets('Replace asks first; Cancel restores nothing', (tester) async {
      final app = await opened(tester);

      await app.tapText(l10n.restoreReplace);
      expect(find.text(l10n.replaceTitle), findsOneWidget);
      expect(find.text(l10n.replaceBody), findsOneWidget);
      await app.tapText(l10n.cancel);

      expect(app.backup.applied, isEmpty);
      expect(find.text(l10n.restoreChoose), findsOneWidget);
      await app.close();
    });

    testWidgets('confirming Replace restores and shows the summary', (
      tester,
    ) async {
      final app = await opened(tester);

      await app.tapText(l10n.restoreReplace);
      await app.tap(find.widgetWithText(FilledButton, l10n.replaceConfirm));

      expect(app.backup.applied.single.$2, isA<ReplaceAll>());
      expect(find.text(l10n.restoreDoneTitle), findsOneWidget);

      await app.tap(button(l10n.restoreDone));
      expect(find.byType(BackupPage), findsOneWidget);
      await app.close();
    });

    testWidgets('while restoring, the page cannot be left', (tester) async {
      final app = await opened(tester);
      app.backup.holdApply = Completer<void>();

      await tester.tap(find.text(l10n.restoreMerge));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text(l10n.restoreWorking), findsOneWidget);

      expect(find.byType(BackButton), findsNothing);
      await tester.binding.handlePopRoute();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(RestoreBackupPage), findsOneWidget);

      app.backup.holdApply!.complete();
      await tester.pumpAndSettle();
      expect(find.text(l10n.restoreDoneTitle), findsOneWidget);
      await app.close();
    });

    testWidgets('a failed restore says the data is unchanged', (tester) async {
      final app = await opened(tester);
      app.backup.applyFailure = FailureKind.backupFailed;

      await app.tapText(l10n.restoreMerge);

      expect(find.text(l10n.restoreFailed), findsOneWidget);
      expect(find.text(l10n.retry), findsOneWidget);
      expect(find.text(l10n.restoreClose), findsOneWidget);
      await app.close();
    });

    for (final (kind, message) in [
      (FailureKind.backupNotABackup, l10n.restoreNotBackup),
      (FailureKind.backupFromNewerVersion, l10n.restoreNewerVersion),
    ]) {
      testWidgets('${kind.name} shows its own message', (tester) async {
        final app = await openAfterPicking(tester);
        app.backup.openFailure = kind;
        await type(tester, 0, 'anything');

        await app.tap(button(l10n.restoreOpen));

        expect(find.text(message), findsOneWidget);
        expect(find.text(l10n.restoreClose), findsOneWidget);
        await app.close();
      });
    }

    testWidgets('Close after a failure goes back to Backup', (tester) async {
      final app = await openAfterPicking(tester);
      app.backup.openFailure = FailureKind.backupNotABackup;
      await type(tester, 0, 'anything');
      await app.tap(button(l10n.restoreOpen));

      await app.tap(find.widgetWithText(OutlinedButton, l10n.restoreClose));

      expect(find.byType(BackupPage), findsOneWidget);
      await app.close();
    });

    testWidgets('leaving with an opened backup discards it', (tester) async {
      final app = await opened(tester);

      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(app.backup.discarded, [app.backup.session]);
      await app.close();
    });
  });
}
