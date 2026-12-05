import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/features/certificates/presentation/widgets/certificate_row.dart';
import 'package:my_hub/features/home/presentation/widgets/home_certificates_row.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';

import '../../../support/app_harness.dart';
import '../../../support/certificate_fakes.dart';
import '../../../support/fakes.dart';

void main() {
  for (final language in ['en', 'ar']) {
    final l10n = lookupAppLocalizations(Locale(language));
    final towardStart = Offset(language == 'ar' ? 200 : -200, 0);

    Future<AppHarness> openList(WidgetTester tester, {int count = 2}) async {
      tester.platformDispatcher.localesTestValue = [Locale(language)];
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      seedFinishedOwner();
      final app = AppHarness(tester);
      app.certificates.items.addAll([
        for (var id = 1; id <= count; id++)
          aCertificate(id: id, title: 'Certificate $id'),
      ]);
      await app.launch();
      await app.tap(find.byType(HomeCertificatesRow));
      return app;
    }

    Future<void> swipe(WidgetTester tester, int row, [Offset? offset]) async {
      await tester.drag(
        find.byType(CertificateRow).at(row),
        offset ?? towardStart,
      );
      await tester.pumpAndSettle();
    }

    final deleteButton = find.text(l10n.swipeDelete);

    testWidgets('swiping reveals only Delete, in one row: $language', (
      tester,
    ) async {
      final app = await openList(tester);
      expect(deleteButton, findsNothing);

      await swipe(tester, 0, -towardStart);
      expect(deleteButton, findsNothing);
      await swipe(tester, 0);
      expect(deleteButton, findsOneWidget);
      await swipe(tester, 1);
      expect(deleteButton, findsOneWidget);
      expect(app.certificates.items, hasLength(2));
      await app.close();
    });

    testWidgets('swiping back or touching elsewhere closes: $language', (
      tester,
    ) async {
      final app = await openList(tester);

      await swipe(tester, 0);
      await swipe(tester, 0, -towardStart);
      expect(deleteButton, findsNothing);

      await swipe(tester, 0);
      await app.tap(find.text(l10n.certTagline));
      expect(deleteButton, findsNothing);

      await swipe(tester, 0);
      await app.tap(find.byType(CertificateRow).first);
      expect(deleteButton, findsNothing);
      expect(find.byType(CertificateRow), findsNWidgets(2));
      await app.close();
    });

    testWidgets('Delete asks first, and Cancel keeps it: $language', (
      tester,
    ) async {
      final app = await openList(tester);
      await swipe(tester, 0);

      await app.tap(deleteButton);
      expect(find.text(l10n.deleteTitle), findsOneWidget);
      expect(find.text(l10n.deleteBody), findsOneWidget);
      await app.tapText(l10n.cancel);
      expect(app.certificates.items, hasLength(2));

      await swipe(tester, 0);
      await app.tap(deleteButton);
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(app.certificates.items, hasLength(2));
      await app.close();
    });

    testWidgets('confirming deletes the swiped row: $language', (tester) async {
      final app = await openList(tester);
      await swipe(tester, 1);
      await app.tap(deleteButton);

      await app.tapText(l10n.deleteConfirm);

      expect(app.certificates.deleted.keys, [2]);
      await app.close();
    });

    testWidgets('a screen reader can delete a row: $language', (tester) async {
      final semantics = tester.ensureSemantics();
      final app = await openList(tester, count: 1);
      final node = tester.getSemantics(find.byType(CertificateRow));
      final id = CustomSemanticsAction.getIdentifier(
        CustomSemanticsAction(label: l10n.swipeDelete),
      );
      expect(node.getSemanticsData().customSemanticsActionIds, contains(id));

      tester.binding.performSemanticsAction(
        SemanticsActionEvent(
          type: SemanticsAction.customAction,
          viewId: tester.view.viewId,
          nodeId: node.id,
          arguments: id,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(l10n.deleteTitle), findsOneWidget);
      semantics.dispose();
      await app.close();
    });

    testWidgets('deleting the last one from detail shows empty: $language', (
      tester,
    ) async {
      final app = await openList(tester, count: 1);
      await app.tap(find.byType(CertificateRow));
      await app.tap(find.byTooltip(l10n.deleteAction));

      await app.tapText(l10n.deleteConfirm);

      expect(find.text(l10n.certEmptyTitle), findsOneWidget);
      await app.close();
    });
  }
}
