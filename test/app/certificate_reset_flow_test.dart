import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/features/home/presentation/widgets/home_certificates_row.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';

import '../support/app_harness.dart';
import '../support/certificate_fakes.dart';
import '../support/fakes.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));
  final undo = find.widgetWithText(TextButton, l10n.undo);

  AppHarness harness(WidgetTester tester) {
    final app = AppHarness(tester);
    app.certificates.items.add(aCertificate(title: 'First'));
    app.certificates.deleted[2] = aCertificate(id: 2);
    return app;
  }

  void expectErased(AppHarness app) {
    expect(app.localData.erasures, 1);
    expect(app.certificates.items, isEmpty);
    expect(app.certificates.deleted, isEmpty);
    expect(find.text(l10n.toastResetB), findsOneWidget);
    expect(undo, findsNothing);
  }

  Future<void> tap(AppHarness app, Finder finder) async {
    await app.tester.ensureVisible(finder);
    await app.pumpFrames();
    await app.tester.tap(finder);
    await app.pumpFrames();
  }

  testWidgets('Reset after a delete erases and withdraws Undo', (tester) async {
    seedFinishedOwner();
    final app = harness(tester)
      ..certificates.items.add(aCertificate(id: 3, title: 'Third'));
    await app.launch();
    await app.tap(find.byType(HomeCertificatesRow));
    await app.tap(find.text('First'));
    await app.tap(find.byTooltip(l10n.deleteAction));
    await tap(app, find.text(l10n.deleteConfirm));
    expect(undo, findsOneWidget);
    app.certificates
      ..isUnreadable = true
      ..notifyChanged();
    await app.pumpFrames();

    await tap(app, find.text(l10n.resetApp));
    await tap(app, find.text(l10n.resetConfirm));

    expectErased(app);
    await app.close();
  });

  testWidgets('forgot PIN erases the certificates', (tester) async {
    seedFinishedOwner(pin: '1234');
    final app = harness(tester);
    await app.launch();
    for (var attempt = 0; attempt < 5; attempt++) {
      await app.enterPin('0000');
    }

    await app.tapText(l10n.forgotPin);
    await app.tapText(l10n.forgotConfirm);

    expectErased(app);
    await app.close();
  });

  testWidgets('Reset from a load error erases the certificates', (
    tester,
  ) async {
    seedFinishedOwner();
    final app = harness(tester)..certificates.isUnreadable = true;
    await app.launch();

    await app.tapText(l10n.resetApp);
    await app.tapText(l10n.resetConfirm);

    expectErased(app);
    await app.close();
  });
}
