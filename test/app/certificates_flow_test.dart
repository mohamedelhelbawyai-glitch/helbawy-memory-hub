import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/features/certificates/presentation/widgets/certificate_file_preview.dart';
import 'package:my_hub/features/certificates/presentation/widgets/certificate_link_row.dart';
import 'package:my_hub/features/certificates/presentation/widgets/certificate_row.dart';
import 'package:my_hub/features/home/presentation/widgets/home_certificates_row.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';
import 'package:my_hub/shared/widgets/layout/app_navigation_bar.dart';

import '../support/app_harness.dart';
import '../support/certificate_fakes.dart';
import '../support/certificate_form.dart';
import '../support/fakes.dart';

const _away = Duration(minutes: 2);
const _lockTitle = 'Enter your PIN';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  Future<(AppHarness, CertificateForm)> unlocked(WidgetTester tester) async {
    seedFinishedOwner(pin: '1234');
    final app = AppHarness(tester);
    await app.launch();
    await app.enterPin('1234');
    return (app, CertificateForm(app));
  }

  void expectLocked() {
    expect(find.text(_lockTitle), findsOneWidget);
    expect(find.text(l10n.certNewTitle), findsNothing);
    expect(find.text('Cloud'), findsNothing);
  }

  testWidgets('adding a certificate puts it in the list and says Saved', (
    tester,
  ) async {
    final (app, form) = await unlocked(tester);
    await form.open(l10n);
    await form.fillRequired();
    await form.attachFile(l10n);

    await app.tapText(l10n.save);

    expect(find.byType(CertificateRow), findsOneWidget);
    expect(find.text('Cloud'), findsOneWidget);
    expect(find.text(l10n.savedTitle), findsOneWidget);
    expect(find.text(l10n.savedBody), findsOneWidget);
    expect(app.attachments.discarded, isEmpty);
    await app.close();
  });

  testWidgets('locking during an attach keeps entries and the file', (
    tester,
  ) async {
    final (app, form) = await unlocked(tester);
    await form.open(l10n);
    await form.fillRequired();
    app.attachments.hold = Completer();
    await app.tap(find.text(l10n.attachHelp));
    await tester.tap(find.text(l10n.sourceCamera));
    await app.pumpFrames();

    await app.background(_away);
    expectLocked();
    app.attachments.hold!.complete();
    await tester.pumpAndSettle();
    await app.enterPin('1234');

    expect(find.text('Cloud'), findsOneWidget);
    expect(find.text('proof.jpg'), findsOneWidget);
    expect(app.attachments.discarded, isEmpty);
    await app.close();
  });

  testWidgets('locking under the discard dialog returns to the entries', (
    tester,
  ) async {
    final (app, form) = await unlocked(tester);
    await form.open(l10n);
    await form.fillRequired();
    await app.tapText(l10n.cancel);

    await app.background(_away);
    expectLocked();
    expect(find.text(l10n.discardTitle).hitTestable(), findsNothing);
    await app.enterPin('1234');
    expect(find.text(l10n.discardTitle), findsOneWidget);
    await app.tapText(l10n.keepEditing);

    expect(find.text('Cloud'), findsOneWidget);
    expect(find.byType(TextField), findsWidgets);
    await app.close();
  });

  testWidgets('locking under the Saved message returns to the list', (
    tester,
  ) async {
    final (app, form) = await unlocked(tester);
    await form.open(l10n);
    await form.fillRequired();
    await app.tapText(l10n.save);

    await app.background(_away);
    expect(find.text(_lockTitle), findsOneWidget);
    await app.enterPin('1234');

    expect(find.byType(CertificateRow), findsOneWidget);
    await app.close();
  });

  testWidgets('from Home the file is full screen in three taps', (
    tester,
  ) async {
    final (app, _) = await unlocked(tester);
    app.certificates.items.add(aCertificate(file: aFile()));
    app.certificates.notifyChanged();
    await tester.pumpAndSettle();

    await app.tap(find.byType(HomeCertificatesRow));
    await app.tap(find.byType(CertificateRow));
    expect(find.byType(AppNavigationBar), findsOneWidget);
    await app.tap(find.byType(CertificateFilePreview));

    expect(find.byType(InteractiveViewer), findsOneWidget);
    expect(find.byTooltip(l10n.viewerClose), findsOneWidget);
    expect(find.byType(AppNavigationBar), findsNothing);
    await app.close();
  });

  Future<AppHarness> openDetail(WidgetTester tester) async {
    final (app, _) = await unlocked(tester);
    app.certificates.items.add(
      aCertificate(file: aFile(), link: 'https://example.com/c'),
    );
    app.certificates.notifyChanged();
    await tester.pumpAndSettle();
    await app.tap(find.byType(HomeCertificatesRow));
    await app.tap(find.byType(CertificateRow));
    return app;
  }

  for (final away in ['viewer', 'share sheet', 'browser']) {
    testWidgets('locking over the $away returns to the same screen', (
      tester,
    ) async {
      final app = await openDetail(tester);
      switch (away) {
        case 'viewer':
          await app.tap(find.byType(CertificateFilePreview));
        case 'share sheet':
          await app.tapText(l10n.fileShare);
          expect(app.sharing.shared, hasLength(1));
        case _:
          await app.tap(find.byType(CertificateLinkRow));
          expect(app.links.opened, [Uri.parse('https://example.com/c')]);
      }

      await app.background(_away);
      expect(find.text(_lockTitle), findsOneWidget);
      expect(find.text('proof.jpg'), findsNothing);
      await app.enterPin('1234');

      expect(find.text('proof.jpg'), findsOneWidget);
      expect(
        find.byTooltip(l10n.viewerClose),
        away == 'viewer' ? findsOneWidget : findsNothing,
      );
      await app.close();
    });
  }
}
