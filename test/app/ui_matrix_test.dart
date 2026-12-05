import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';

import '../support/app_harness.dart';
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

        testWidgets('storage error fits: $name', (tester) async {
          useDevice(tester);
          seedStorage(preferences: {'installed': true, 'lockEnabled': true});
          final app = AppHarness(tester);
          await app.launch();
          await app.tapText(l10n.resetApp);
          await app.tapText(l10n.cancel);
          await app.close();
        });
      }
    }
  }
}
