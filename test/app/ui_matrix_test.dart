import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/certificates/presentation/widgets/certificate_file_preview.dart';
import 'package:my_hub/features/certificates/presentation/widgets/certificate_row.dart';
import 'package:my_hub/features/home/presentation/widgets/home_certificates_row.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';

import '../support/app_harness.dart';
import '../support/certificate_fakes.dart';
import '../support/certificate_form.dart';
import '../support/fakes.dart';

/// Walks every screen on a small phone with large text. A clipped or
/// overflowing layout fails the test.
void main() {
  for (final language in ['en', 'ar']) {
    for (final brightness in Brightness.values) {
      for (final textScale in [1.0, 2.0]) {
        final name = '$language ${brightness.name} text x$textScale';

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

        final l10n = lookupAppLocalizations(Locale(language));

        testWidgets('welcome and PIN setup fit: $name', (tester) async {
          useDevice(tester);
          emptyStorage();
          final app = AppHarness(tester);
          await app.launch();
          await app.tapText(l10n.next);
          await app.tapText(l10n.next);
          await app.tapText(l10n.appLock);
          await app.enterPin('1234');
          await app.enterPin('4321');
          expect(find.text(l10n.pinMismatch), findsOneWidget);
          await app.enterPin('1234');
          await app.enterPin('1234');
          await app.tapText(l10n.wStart);
          expect(find.text(l10n.homeEmptyTitle), findsOneWidget);
          await app.close();
        });

        testWidgets('lock, home, settings and dialogs fit: $name', (
          tester,
        ) async {
          useDevice(tester);
          seedFinishedOwner(pin: '1234', biometric: true);
          final app = AppHarness(tester);
          await app.launch();
          for (var attempt = 0; attempt < 5; attempt++) {
            await app.enterPin('0000');
          }
          await app.tapText(l10n.forgotPin);
          await app.tapText(l10n.cancel);
          await app.wait(const Duration(seconds: 30));
          await app.enterPin('1234');
          await app.tapText(l10n.tabSettings);
          await app.tapText(l10n.lockAfter);
          await app.tapText(l10n.lockAfter15);
          await app.dismissSnackBar();
          await app.tapText(l10n.changePin);
          await app.tapText(l10n.cancel);
          final direction = Directionality.of(
            tester.element(find.text(l10n.changePin)),
          );
          expect(
            direction,
            language == 'ar' ? TextDirection.rtl : TextDirection.ltr,
          );
          await app.close();
        });

        testWidgets('certificate screens fit: $name', (tester) async {
          useDevice(tester);
          seedFinishedOwner();
          final app = AppHarness(tester);
          app.certificates.items.add(
            aCertificate(
              title: 'A very long certificate title ' * 3,
              issuer: 'An issuer with a very long name ' * 2,
              expiryDate: DateTime(2026, 12, 20),
              credentialId: 'ABC-123456789-XYZ-000000000000',
              link: 'https://verify.example.com/a/very/long/address/indeed',
              description: 'What it covers, when to renew. ' * 4,
              tags: ['a rather long tag name here', 'cloud', 'three', 'four'],
              file: aFile(name: 'a-very-long-file-name-for-a-proof-file.jpg'),
            ),
          );
          await app.launch();
          await app.tap(find.byType(HomeCertificatesRow));
          await app.tapText(l10n.certAdd);
          await app.tapText(l10n.save);
          final form = CertificateForm(app);
          await form.addTag('a rather long tag name that goes on');
          await form.attachFile(l10n);
          await app.tap(find.text(l10n.fileReplace));
          await app.tap(find.text(l10n.cancel).last);
          app.certificates.createFailure = FailureKind.storageFull;
          await form.fillRequired();
          await app.tapText(l10n.save);
          expect(find.text(l10n.storageFullBody), findsOneWidget);
          await app.tapText(l10n.cancel);
          await app.tapText(l10n.discard);
          await app.tap(find.byType(CertificateRow));
          await app.tap(find.byType(CertificateFilePreview));
          await app.tap(find.byTooltip(l10n.viewerClose));
          expect(find.text(l10n.fileShare), findsOneWidget);
          await app.tap(find.byTooltip(l10n.editAction));
          expect(find.text(l10n.certEditTitle), findsOneWidget);
          await app.tapText(l10n.saveChanges);
          await app.dismissSnackBar();
          await app.tap(find.byTooltip(l10n.deleteAction));
          expect(find.text(l10n.deleteBody), findsOneWidget);
          await app.tapText(l10n.cancel);
          await tester.tap(find.byType(BackButton));
          await tester.pumpAndSettle();
          await tester.drag(
            find.byType(CertificateRow),
            Offset(language == 'ar' ? 200 : -200, 0),
          );
          await tester.pumpAndSettle();
          await app.tap(find.text(l10n.swipeDelete));
          await tester.ensureVisible(find.text(l10n.deleteConfirm));
          await app.pumpFrames();
          await tester.tap(find.text(l10n.deleteConfirm));
          await app.pumpFrames();
          expect(find.text(l10n.undo), findsOneWidget);
          await app.close();
        });

        testWidgets('storage error fits: $name', (tester) async {
          useDevice(tester);
          seedStorage(preferences: {'installed': true, 'lockEnabled': true});
          final app = AppHarness(tester)..marker.isPresent = true;
          await app.launch();
          await app.tapText(l10n.resetApp);
          await app.tapText(l10n.cancel);
          await app.close();
        });
      }
    }
  }
}
