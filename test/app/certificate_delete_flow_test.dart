import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/certificates/presentation/bloc/certificate_form_bloc.dart';
import 'package:my_hub/features/certificates/presentation/widgets/certificate_file_preview.dart';
import 'package:my_hub/features/certificates/presentation/widgets/certificate_row.dart';
import 'package:my_hub/features/home/presentation/widgets/home_certificates_row.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';
import 'package:my_hub/utils/style/app_motion.dart';

import '../support/app_harness.dart';
import '../support/certificate_fakes.dart';
import '../support/certificate_form.dart';
import '../support/fakes.dart';

const _lockTitle = 'Enter your PIN';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));
  final undo = find.widgetWithText(TextButton, l10n.undo);
  final line = find.byKey(const ValueKey('undo-line'));

  Future<AppHarness> launch(WidgetTester tester, {String? pin}) async {
    seedFinishedOwner(pin: pin);
    final app = AppHarness(tester);
    app.certificates.items.addAll([
      aCertificate(title: 'First', file: aFile()),
      aCertificate(id: 2, title: 'Second'),
    ]);
    await app.launch();
    if (pin != null) await app.enterPin(pin);
    return app;
  }

  /// The running-out line never lets the tree settle before it ends, and each
  /// step may use only a little of its five seconds.
  Future<void> frames(AppHarness app) async {
    for (var frame = 0; frame < 6; frame++) {
      await app.tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> tap(AppHarness app, Finder finder) async {
    await app.tester.ensureVisible(finder);
    await app.tester.pump();
    await app.tester.tap(finder);
    await frames(app);
  }

  Future<void> pass(AppHarness app, Duration duration) async {
    app.clock.advance(duration);
    await app.tester.pump(duration);
    await frames(app);
  }

  Future<void> deleteFirst(AppHarness app) async {
    await app.tap(find.byType(HomeCertificatesRow));
    await app.tap(find.text('First'));
    await app.tap(find.byTooltip(l10n.deleteAction));
    await tap(app, find.text(l10n.deleteConfirm));
  }

  /// Adds a certificate from the list, without letting the line run out.
  Future<void> saveNew(AppHarness app) async {
    await tap(app, find.text(l10n.certAdd));
    for (final field in [
      CertificateTextField.title,
      CertificateTextField.issuer,
    ]) {
      await app.tester.enterText(
        find.descendant(
          of: find.byKey(ValueKey(field)),
          matching: find.byType(TextField),
        ),
        'New',
      );
    }
    await app.tester.pump();
    await tap(app, find.text(l10n.save));
  }

  void expectOnDetailOfFirst() {
    expect(find.byTooltip(l10n.editAction), findsOneWidget);
    expect(find.text('First'), findsOneWidget);
  }

  testWidgets('the message lasts five seconds', (tester) async {
    final app = await launch(tester);

    await deleteFirst(app);

    expect(find.text(l10n.deletedMessage), findsOneWidget);
    expect(undo, findsOneWidget);
    expect(find.byType(CertificateRow), findsOneWidget);
    await pass(app, AppMotion.undo);
    expect(find.text(l10n.deletedMessage), findsNothing);
    expect(app.certificates.deleted.keys, [1]);
    await app.close();
  });

  for (final language in ['en', 'ar']) {
    testWidgets('the line runs out toward the start: $language', (
      tester,
    ) async {
      final words = lookupAppLocalizations(Locale(language));
      tester.platformDispatcher.localesTestValue = [Locale(language)];
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      final app = await launch(tester);
      await app.tap(find.byType(HomeCertificatesRow));
      await app.tap(find.text('First'));
      await app.tap(find.byTooltip(words.deleteAction));
      await tap(app, find.text(words.deleteConfirm));

      final before = tester.getRect(line);
      await tester.pump(const Duration(seconds: 1));
      final after = tester.getRect(line);

      expect(after.width, lessThan(before.width));
      if (language == 'ar') {
        expect(after.right, before.right);
      } else {
        expect(after.left, before.left);
      }
      await app.close();
    });
  }

  testWidgets('Undo applies to the latest delete only', (tester) async {
    final app = await launch(tester);
    await deleteFirst(app);
    await tap(app, find.byType(CertificateRow));
    await tap(app, find.byTooltip(l10n.deleteAction));
    await tap(app, find.text(l10n.deleteConfirm));
    await frames(app); // The newer message is still sliding in.

    await tap(app, undo);

    expect(app.certificates.deleted.keys, [1]);
    expect(find.text('Second'), findsOneWidget);
    expect(find.byTooltip(l10n.editAction), findsOneWidget);
    await app.close();
  });

  for (final from in ['list', 'Home', 'Settings', 'detail']) {
    testWidgets('Undo from $from opens the certificate', (tester) async {
      final app = await launch(tester);
      await deleteFirst(app);
      switch (from) {
        case 'Home':
          await tap(app, find.byTooltip('Back'));
        case 'Settings':
          await tap(app, find.text(l10n.tabSettings));
        case 'detail':
          await tap(app, find.text('Second'));
      }

      await tap(app, undo);

      expectOnDetailOfFirst();
      expect(app.certificates.deleted, isEmpty);
      await app.close();
    });
  }

  testWidgets('Undo on the form restores and stays there', (tester) async {
    final app = await launch(tester);
    await deleteFirst(app);
    await tap(app, find.text(l10n.certAdd));

    await tap(app, undo);

    expect(find.text(l10n.certNewTitle), findsOneWidget);
    expect(app.certificates.deleted, isEmpty);
    await app.close();
  });

  testWidgets('Undo on the viewer restores and stays there', (tester) async {
    final app = await launch(tester);
    app.certificates.items.add(
      aCertificate(id: 3, title: 'Third', file: aFile()),
    );
    await deleteFirst(app);
    await tap(app, find.text('Third'));
    await tap(app, find.byType(CertificateFilePreview));

    await tap(app, undo);

    expect(find.byTooltip(l10n.viewerClose), findsOneWidget);
    expect(app.certificates.deleted, isEmpty);
    await app.close();
  });

  testWidgets('Undo on a PIN screen restores and stays there', (tester) async {
    final app = await launch(tester);
    await deleteFirst(app);
    await tap(app, find.text(l10n.tabSettings));
    await tap(app, find.text(l10n.appLock));
    await tap(app, undo);

    expect(find.byKey(const ValueKey('pin-key-1')), findsOneWidget);
    expect(app.certificates.deleted, isEmpty);
    await app.close();
  });

  testWidgets('Saved replaces Undo, which returns for the time left', (
    tester,
  ) async {
    final app = await launch(tester);
    await deleteFirst(app);
    await saveNew(app);

    expect(find.text(l10n.savedTitle), findsOneWidget);
    expect(undo, findsNothing);

    tester
        .state<ScaffoldMessengerState>(find.byType(ScaffoldMessenger))
        .hideCurrentSnackBar();
    await frames(app);

    expect(find.text(l10n.savedTitle), findsNothing);
    expect(undo, findsOneWidget);
    await app.close();
  });

  testWidgets('an offer that ran out behind Saved does not return', (
    tester,
  ) async {
    final app = await launch(tester);
    await deleteFirst(app);
    await saveNew(app);

    await pass(app, AppMotion.undo);

    expect(undo, findsNothing);
    await app.close();
  });

  testWidgets('time runs while locked, and the lock screen stays bare', (
    tester,
  ) async {
    final app = await launch(tester, pin: '1234');
    await deleteFirst(app);

    await app.background(const Duration(minutes: 2));

    expect(find.text(_lockTitle), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
    await app.enterPin('1234');
    expect(undo, findsNothing);
    await app.close();
  });

  testWidgets('Undo returns after unlocking with time left', (tester) async {
    seedFinishedOwner(pin: '1234', lockAfterMinutes: 0);
    final app = AppHarness(tester);
    app.certificates.items.add(aCertificate(title: 'First'));
    await app.launch();
    await app.enterPin('1234');
    await deleteFirst(app);

    await app.background(const Duration(seconds: 2));
    expect(find.text(_lockTitle), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
    for (final digit in '1234'.split('')) {
      await tap(app, find.byKey(ValueKey('pin-key-$digit')));
    }

    expect(undo, findsOneWidget);
    await app.close();
  });

  testWidgets('Saved is cleared when the app locks', (tester) async {
    final app = await launch(tester, pin: '1234');
    await app.tap(find.byType(HomeCertificatesRow));
    await app.tap(find.text(l10n.certAdd));
    final form = CertificateForm(app);
    await form.fillRequired();
    await tap(app, find.text(l10n.save));
    expect(find.text(l10n.savedTitle), findsOneWidget);

    await app.background(const Duration(minutes: 2));

    expect(find.text(_lockTitle), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
    await app.close();
  });

  testWidgets('a failed delete is reported and keeps the certificate', (
    tester,
  ) async {
    final app = await launch(tester);
    app.certificates.deleteFailure = FailureKind.saveFailed;

    await deleteFirst(app);

    expect(find.text(l10n.couldNotSave), findsOneWidget);
    expect(undo, findsNothing);
    expectOnDetailOfFirst();
    await app.close();
  });

  testWidgets('Undo returns after a failure message replaced it', (
    tester,
  ) async {
    final app = await launch(tester);
    await deleteFirst(app);
    app.certificates.deleteFailure = FailureKind.saveFailed;
    await tap(app, find.byType(CertificateRow));
    await tap(app, find.byTooltip(l10n.deleteAction));
    await tap(app, find.text(l10n.deleteConfirm));
    expect(find.text(l10n.couldNotSave), findsOneWidget);
    expect(undo, findsNothing);

    tester
        .state<ScaffoldMessengerState>(find.byType(ScaffoldMessenger))
        .hideCurrentSnackBar();
    await frames(app);

    expect(undo, findsOneWidget);
    await app.close();
  });

  testWidgets('a failed Undo is reported and offered again', (tester) async {
    final app = await launch(tester);
    await deleteFirst(app);
    app.certificates.restoreFailure = FailureKind.saveFailed;

    await tap(app, undo);

    expect(find.text(l10n.couldNotSave), findsOneWidget);
    app.certificates.restoreFailure = null;
    await frames(app);
    await tap(app, undo);
    expectOnDetailOfFirst();
    await app.close();
  });

  testWidgets('Home and the list count only what is not deleted', (
    tester,
  ) async {
    final app = await launch(tester);
    await deleteFirst(app);
    expect(find.byType(CertificateRow), findsOneWidget);
    await tap(app, find.byTooltip('Back'));
    expect(find.text(l10n.itemCount(1)), findsOneWidget);

    await tap(app, undo);
    await app.close();
    await app.launch();

    expect(find.text(l10n.itemCount(2)), findsOneWidget);
    await app.close();
  });
}
