import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/features/certificates/presentation/bloc/certificate_form_bloc.dart';
import 'package:my_hub/features/certificates/presentation/widgets/certificate_row.dart';
import 'package:my_hub/features/home/presentation/widgets/home_certificates_row.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';

import '../../../support/app_harness.dart';
import '../../../support/certificate_fakes.dart';
import '../../../support/certificate_form.dart';
import '../../../support/fakes.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  Future<(AppHarness, CertificateForm)> openDetail(WidgetTester tester) async {
    seedFinishedOwner();
    final app = AppHarness(tester);
    app.certificates.items.add(aCertificate(file: aFile()));
    await app.launch();
    await app.tap(find.byType(HomeCertificatesRow));
    await app.tap(find.byType(CertificateRow));
    return (app, CertificateForm(app));
  }

  Future<(AppHarness, CertificateForm)> openEdit(WidgetTester tester) async {
    final (app, form) = await openDetail(tester);
    await app.tap(find.byTooltip(l10n.editAction));
    return (app, form);
  }

  testWidgets('Edit opens the form with the stored values', (tester) async {
    final (app, form) = await openEdit(tester);

    expect(find.text(l10n.certEditTitle), findsOneWidget);
    expect(find.text(l10n.saveChanges), findsOneWidget);
    expect(
      form.field(CertificateTextField.title).controller!.text,
      'Cloud practitioner',
    );
    expect(find.text('proof.jpg'), findsOneWidget);
    await app.close();
  });

  testWidgets('saving returns to the detail screen with Saved', (tester) async {
    final (app, form) = await openEdit(tester);
    await form.type(CertificateTextField.title, 'Renamed');

    await app.tapText(l10n.saveChanges);

    expect(find.byTooltip(l10n.editAction), findsOneWidget);
    expect(find.text('Renamed'), findsOneWidget);
    expect(find.text(l10n.savedTitle), findsOneWidget);
    await app.close();
  });

  testWidgets('Keep editing stays, Discard changes nothing', (tester) async {
    final (app, form) = await openEdit(tester);
    await form.type(CertificateTextField.title, 'Renamed');

    await app.tapText(l10n.cancel);
    await app.tapText(l10n.keepEditing);
    expect(find.text('Renamed'), findsOneWidget);

    await app.tapText(l10n.cancel);
    await app.tapText(l10n.discard);

    expect(find.byTooltip(l10n.editAction), findsOneWidget);
    expect(find.text('Cloud practitioner'), findsOneWidget);
    expect(app.certificates.updated, isEmpty);
    await app.close();
  });

  testWidgets('Back and Cancel are blocked while saving', (tester) async {
    final (app, form) = await openEdit(tester);
    await form.type(CertificateTextField.title, 'Renamed');
    app.certificates.holdSave = Completer();
    await tester.ensureVisible(find.text(l10n.saveChanges));
    await tester.tap(find.text(l10n.saveChanges));
    await app.pumpFrames();

    final cancel = tester.widget<OutlinedButton>(
      find.widgetWithText(OutlinedButton, l10n.cancel),
    );
    expect(cancel.onPressed, isNull);
    await tester.binding.handlePopRoute();
    await app.pumpFrames();

    expect(find.text(l10n.discardTitle), findsNothing);
    expect(find.text(l10n.certEditTitle), findsOneWidget);
    app.certificates.holdSave!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Renamed'), findsOneWidget);
    await app.close();
  });

  testWidgets('on iOS a swipe from the edge cannot drop a changed form', (
    tester,
  ) async {
    final (app, form) = await openEdit(tester);
    await form.type(CertificateTextField.title, 'Renamed');

    await tester.timedDragFrom(
      const Offset(5, 300),
      const Offset(600, 0),
      const Duration(milliseconds: 300),
    );
    await tester.pumpAndSettle();

    expect(find.text(l10n.certEditTitle), findsOneWidget);
    expect(find.text('Renamed'), findsOneWidget);
    await app.close();
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('a certificate that cannot be read offers a retry', (
    tester,
  ) async {
    final (app, _) = await openDetail(tester);
    app.certificates.isUnreadable = true;

    await app.tap(find.byTooltip(l10n.editAction));
    expect(find.text(l10n.retry), findsOneWidget);

    app.certificates.isUnreadable = false;
    await app.tapText(l10n.retry);
    expect(find.text(l10n.saveChanges), findsOneWidget);
    await app.close();
  });
}
