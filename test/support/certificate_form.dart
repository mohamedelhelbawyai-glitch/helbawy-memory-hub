import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/features/certificates/presentation/bloc/certificate_form_bloc.dart';
import 'package:my_hub/features/home/presentation/widgets/home_certificates_row.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';

import 'app_harness.dart';

/// Drives the certificate form of a running app.
class CertificateForm {
  const CertificateForm(this.app);

  final AppHarness app;

  WidgetTester get tester => app.tester;

  /// From Home.
  Future<void> open(AppLocalizations l10n) async {
    await app.tap(find.byType(HomeCertificatesRow));
    await app.tapText(l10n.certAdd);
  }

  Finder _input(CertificateTextField field) => find.descendant(
    of: find.byKey(ValueKey(field)),
    matching: find.byType(TextField),
  );

  TextField field(CertificateTextField field) =>
      tester.widget<TextField>(_input(field));

  Future<void> type(CertificateTextField field, String text) async {
    await tester.ensureVisible(_input(field));
    await tester.enterText(_input(field), text);
    await tester.pumpAndSettle();
  }

  Future<void> fillRequired() async {
    await type(CertificateTextField.title, 'Cloud');
    await type(CertificateTextField.issuer, 'Academy');
  }

  Future<void> addTag(String tag) async {
    final input = find.byType(TextField).last;
    await tester.ensureVisible(input);
    await tester.enterText(input, tag);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
  }

  Future<void> attachFile(AppLocalizations l10n) async {
    await app.tap(find.text(l10n.attachHelp));
    await app.tapText(l10n.sourceFiles);
  }
}
