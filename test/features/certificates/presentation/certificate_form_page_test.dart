import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/certificates/domain/entities/attach_outcome.dart';
import 'package:my_hub/features/certificates/presentation/bloc/certificate_form_bloc.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';
import 'package:my_hub/shared/widgets/layout/app_navigation_bar.dart';

import '../../../support/app_harness.dart';
import '../../../support/certificate_form.dart';
import '../../../support/fakes.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  Future<(AppHarness, CertificateForm)> openForm(WidgetTester tester) async {
    seedFinishedOwner();
    final app = AppHarness(tester);
    await app.launch();
    final form = CertificateForm(app);
    await form.open(l10n);
    return (app, form);
  }

  testWidgets('shows every field in order, without tabs', (tester) async {
    final (app, _) = await openForm(tester);

    expect(find.text(l10n.certNewTitle), findsOneWidget);
    expect(find.byType(AppNavigationBar), findsNothing);
    final labels = [
      l10n.fieldTitle,
      l10n.fieldIssuer,
      l10n.fieldIssueDate,
      '${l10n.fieldExpiryDate} (optional)',
      '${l10n.fieldCredentialId} (optional)',
      '${l10n.fieldLink} (optional)',
      '${l10n.fieldDescription} (optional)',
      '${l10n.fieldTags} (optional)',
      '${l10n.fieldFile} (optional)',
    ];
    final tops = [
      for (final label in labels) tester.getTopLeft(find.text(label)).dy,
    ];
    expect(tops, orderedEquals([...tops]..sort()));
    expect(find.text(l10n.hintTitle), findsOneWidget);
    expect(find.text(l10n.hintIssuer), findsOneWidget);
    expect(find.text(l10n.hintDescription), findsOneWidget);
    expect(find.text('5 Dec 2026'), findsOneWidget);
    expect(find.text(l10n.tagHelp), findsOneWidget);
    await app.close();
  });

  testWidgets('the title counts and stops at 80', (tester) async {
    final (app, form) = await openForm(tester);

    await form.type(CertificateTextField.title, 'a' * 90);

    expect(find.textContaining('80 / 80'), findsOneWidget);
    expect(form.field(CertificateTextField.title).controller!.text, 'a' * 80);
    await app.close();
  });

  testWidgets('codes read left to right, typed text its own way', (
    tester,
  ) async {
    final (app, form) = await openForm(tester);

    await form.type(CertificateTextField.title, 'شهادة');
    await form.type(CertificateTextField.credentialId, 'شهادة');

    expect(
      form.field(CertificateTextField.title).textDirection,
      TextDirection.rtl,
    );
    expect(
      form.field(CertificateTextField.credentialId).textDirection,
      TextDirection.ltr,
    );
    expect(
      form.field(CertificateTextField.verificationLink).textDirection,
      TextDirection.ltr,
    );
    await app.close();
  });

  testWidgets('a date can be cleared and picked again', (tester) async {
    final (app, _) = await openForm(tester);

    await app.tap(find.byTooltip(l10n.dateClear));
    expect(find.text(l10n.datePick), findsNWidgets(2));
    await app.tap(find.text(l10n.datePick).first);
    await app.tapText('OK');

    expect(find.text('5 Dec 2026'), findsOneWidget);
    await app.close();
  });

  testWidgets('the Arabic date picker uses Western digits', (tester) async {
    tester.platformDispatcher.localesTestValue = [const Locale('ar')];
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final arabic = lookupAppLocalizations(const Locale('ar'));
    seedFinishedOwner();
    final app = AppHarness(tester);
    await app.launch();
    await CertificateForm(app).open(arabic);

    await app.tapText('5 ديسمبر 2026');

    final shown = tester
        .widgetList<Text>(
          find.descendant(
            of: find.byType(DatePickerDialog),
            matching: find.byType(Text),
          ),
        )
        .map((text) => text.data ?? '')
        .join();
    expect(shown, contains('2026'));
    expect(shown, isNot(matches(RegExp('[٠-٩]'))));
    await app.close();
  });

  testWidgets('tags are added one at a time and removed', (tester) async {
    final (app, form) = await openForm(tester);

    await form.addTag('#aws');
    expect(find.text('aws'), findsOneWidget);

    await app.tap(find.byTooltip('${l10n.tagRemove}: aws'));

    expect(find.text('aws'), findsNothing);
    await app.close();
  });

  testWidgets('the attach sheet offers three sources and Cancel', (
    tester,
  ) async {
    final (app, _) = await openForm(tester);

    await app.tapText(l10n.attachHelp);
    expect(find.text(l10n.attachFrom), findsOneWidget);
    expect(find.text(l10n.sourceFiles), findsOneWidget);
    expect(find.text(l10n.sourceGallery), findsOneWidget);
    expect(find.text(l10n.sourceCamera), findsOneWidget);
    await app.tap(find.text(l10n.cancel).last);

    expect(find.text(l10n.attachFrom), findsNothing);
    expect(app.attachments.sources, isEmpty);
    await app.close();
  });

  testWidgets('shows the chosen file with Replace and Remove', (tester) async {
    final (app, form) = await openForm(tester);

    await form.attachFile(l10n);

    expect(find.text('proof.jpg'), findsOneWidget);
    expect(find.text('JPG · 1.2 MB'), findsOneWidget);
    expect(find.text(l10n.fileReplace), findsOneWidget);
    expect(
      tester.widget<Text>(find.text('proof.jpg')).textDirection,
      TextDirection.ltr,
    );
    await app.tapText(l10n.fileRemove);
    expect(find.text('proof.jpg'), findsNothing);
    await app.close();
  });

  for (final (name, result, message)
      in <(String, Result<AttachOutcome>, String)>[
        ('too large', const Success(AttachTooLarge()), l10n.fileTooLarge),
        ('wrong type', const Success(AttachBadType()), l10n.fileBadType),
        (
          'camera refused',
          const Failed(Failure(FailureKind.permissionDenied)),
          l10n.cameraOff,
        ),
        (
          'unreadable',
          const Failed(Failure(FailureKind.actionFailed)),
          l10n.attachFailed,
        ),
      ]) {
    testWidgets('says why a file is $name', (tester) async {
      final (app, form) = await openForm(tester);
      app.attachments.next = result;

      await form.attachFile(l10n);

      expect(find.text(message), findsOneWidget);
      await app.close();
    });
  }

  testWidgets('inline errors appear and the first one is scrolled to', (
    tester,
  ) async {
    final (app, form) = await openForm(tester);
    await form.type(CertificateTextField.verificationLink, 'example.com');

    await app.tapText(l10n.save);

    expect(find.text(l10n.titleRequired), findsOneWidget);
    expect(find.text(l10n.issuerRequired), findsOneWidget);
    expect(find.text(l10n.badLink), findsOneWidget);
    expect(find.text(l10n.titleRequired).hitTestable(), findsOneWidget);
    expect(app.certificates.created, isEmpty);
    await app.close();
  });

  testWidgets('out of storage shows the banner, which retries', (tester) async {
    final (app, form) = await openForm(tester);
    await form.fillRequired();
    app.certificates.createFailure = FailureKind.storageFull;

    await app.tapText(l10n.save);

    expect(find.text(l10n.storageFullBody), findsOneWidget);
    app.certificates.createFailure = null;
    await app.tapText(l10n.retry);
    expect(find.text(l10n.certNewTitle), findsNothing);
    expect(app.certificates.created, hasLength(2));
    await app.close();
  });

  testWidgets('another save failure keeps the form', (tester) async {
    final (app, form) = await openForm(tester);
    await form.fillRequired();
    app.certificates.createFailure = FailureKind.saveFailed;

    await app.tapText(l10n.save);

    expect(find.text(l10n.couldNotSave), findsOneWidget);
    expect(find.text(l10n.storageFullBody), findsNothing);
    expect(find.text('Cloud'), findsOneWidget);
    await app.close();
  });

  testWidgets('save waits while a file is attached', (tester) async {
    final (app, _) = await openForm(tester);
    app.attachments.hold = Completer();

    await app.tapText(l10n.attachHelp);
    await tester.tap(find.text(l10n.sourceFiles));
    await app.pumpFrames();

    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, l10n.save))
          .onPressed,
      isNull,
    );
    app.attachments.hold!.complete();
    await tester.pumpAndSettle();
    await app.close();
  });

  testWidgets('a clean form closes at once', (tester) async {
    final (app, _) = await openForm(tester);

    await app.tap(find.byType(BackButton));

    expect(find.text(l10n.certNewTitle), findsNothing);
    expect(find.text(l10n.certTagline), findsOneWidget);
    await app.close();
  });

  testWidgets('a tag typed but not added is not a change', (tester) async {
    final (app, _) = await openForm(tester);
    final tag = find.byType(TextField).last;
    await tester.ensureVisible(tag);
    await tester.enterText(tag, 'unadded');

    await app.tap(find.byType(BackButton));

    expect(find.text(l10n.discardTitle), findsNothing);
    expect(find.text(l10n.certNewTitle), findsNothing);
    await app.close();
  });

  for (final way in ['back arrow', 'Cancel', 'system back']) {
    testWidgets('leaving by $way asks about changes', (tester) async {
      final (app, form) = await openForm(tester);
      await form.type(CertificateTextField.title, 'Draft');
      Future<void> leave() async {
        switch (way) {
          case 'back arrow':
            await app.tap(find.byType(BackButton));
          case 'Cancel':
            await app.tapText(l10n.cancel);
          case _:
            await tester.binding.handlePopRoute();
            await tester.pumpAndSettle();
        }
      }

      await leave();
      expect(find.text(l10n.discardTitle), findsOneWidget);
      expect(find.text(l10n.discardBody), findsOneWidget);
      await app.tapText(l10n.keepEditing);
      expect(find.text('Draft'), findsOneWidget);

      await leave();
      await app.tapText(l10n.discard);

      expect(find.text(l10n.certNewTitle), findsNothing);
      expect(find.text(l10n.certTagline), findsOneWidget);
      await app.close();
    });
  }
}
