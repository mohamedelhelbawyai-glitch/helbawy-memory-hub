import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/home/presentation/widgets/home_goals_row.dart';
import 'package:my_hub/features/home/presentation/widgets/home_skills_row.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';
import 'package:my_hub/shared/widgets/stored_data_error.dart';

import '../support/app_harness.dart';
import '../support/certificate_fakes.dart';
import '../support/fakes.dart';
import '../support/goal_fakes.dart';
import '../support/skill_fakes.dart';

const _lockTitle = 'Enter your PIN';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));
  final undo = find.widgetWithText(TextButton, l10n.undo);
  final dart = aSkill(
    name: 'Dart',
    category: 'Programming',
    notes: 'Daily',
    tags: ['mobile'],
    isFavorite: true,
  );

  Future<AppHarness> launch(
    WidgetTester tester, {
    String? pin,
    bool withFigma = true,
  }) async {
    seedFinishedOwner(pin: pin);
    final app = AppHarness(tester);
    app.certificates.items.addAll([
      aCertificate(id: 7, title: 'Flutter expert', issuer: 'Guild'),
      aCertificate(id: 8, title: 'Kotlin basics', issuer: 'Academy'),
    ]);
    app.skills.items.add(dart);
    app.skills.links[1] = [
      aCertificateReference(id: 7, title: 'Flutter expert', issuer: 'Guild'),
      aCertificateReference(id: 8, title: 'Kotlin basics', issuer: 'Academy'),
    ];
    if (withFigma) {
      app.skills.items.add(aSkill(id: 2, name: 'Figma', category: 'Design'));
    }
    app.goals.items.add(aGoal(id: 1, title: 'Alpha'));
    await app.launch();
    if (pin != null) await app.enterPin(pin);
    return app;
  }

  /// The running-out line never lets the tree settle before it ends.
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

  Future<void> deleteDart(AppHarness app) async {
    await app.tap(find.byType(HomeSkillsRow));
    await app.tap(find.text('Dart'));
    await app.tap(find.byTooltip(l10n.deleteAction));
    await tap(app, find.text(l10n.deleteConfirm));
  }

  Future<void> deleteAlpha(AppHarness app) async {
    await tap(app, find.byType(HomeGoalsRow));
    await tap(app, find.text('Alpha'));
    await tap(app, find.byTooltip(l10n.deleteAction));
    await tap(app, find.text(l10n.deleteConfirm));
  }

  testWidgets('deleting a skill offers Undo for five seconds', (tester) async {
    final app = await launch(tester);
    await deleteDart(app);
    expect(find.text('Dart'), findsNothing);
    expect(find.text('// Programming'), findsNothing);
    expect(find.text(l10n.deletedMessage), findsOneWidget);
    expect(undo, findsOneWidget);
    await pass(app, const Duration(seconds: 4));
    expect(undo, findsOneWidget);
    await pass(app, const Duration(seconds: 2));
    expect(undo, findsNothing);
    expect(app.skills.deleted.keys, [1]);
    await app.close();
  });

  testWidgets('Home drops the count and the certificates stay unchanged', (
    tester,
  ) async {
    final app = await launch(tester);
    final certificates = List.of(app.certificates.items);
    await deleteDart(app);
    await tap(app, find.byType(BackButton));
    expect(
      find.descendant(
        of: find.byType(HomeSkillsRow),
        matching: find.text(l10n.itemCount(1)),
      ),
      findsOneWidget,
    );
    expect(app.certificates.items, certificates);
    expect(app.certificates.deleted, isEmpty);
    await app.close();
  });

  testWidgets('Undo brings the skill and its links back and opens it', (
    tester,
  ) async {
    final app = await launch(tester);
    await deleteDart(app);
    await tap(app, undo);
    expect(app.skills.deleted, isEmpty);
    expect(app.skills.items.singleWhere((skill) => skill.id == 1), dart);
    expect(find.byTooltip(l10n.editAction), findsOneWidget);
    expect(find.text('Daily'), findsOneWidget);
    expect(find.text('Flutter expert'), findsOneWidget);
    expect(find.text('Kotlin basics'), findsOneWidget);
    await app.close();
  });

  testWidgets('a skill delete replaces a goal Undo', (tester) async {
    final app = await launch(tester);
    await deleteAlpha(app);
    await tap(app, find.byType(BackButton));
    await deleteDart(app);
    expect(undo, findsOneWidget);
    await frames(app);
    await tap(app, undo.last);
    expect(app.skills.deleted, isEmpty);
    expect(app.goals.deleted.keys, [1]);
    await app.close();
  });

  testWidgets('a goal delete replaces a skill Undo', (tester) async {
    final app = await launch(tester);
    await deleteDart(app);
    await tap(app, find.byType(BackButton));
    await deleteAlpha(app);
    expect(undo, findsOneWidget);
    await frames(app);
    await tap(app, undo.last);
    expect(app.goals.deleted, isEmpty);
    expect(app.skills.deleted.keys, [1]);
    await app.close();
  });

  testWidgets('time runs while locked, and the lock screen stays bare', (
    tester,
  ) async {
    final app = await launch(tester, pin: '1234');
    await deleteDart(app);
    await app.background(const Duration(minutes: 2));
    expect(find.text(_lockTitle), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
    await app.enterPin('1234');
    expect(undo, findsNothing);
    expect(app.skills.deleted.keys, [1]);
    await app.close();
  });

  testWidgets('Undo returns after unlocking with time left', (tester) async {
    seedFinishedOwner(pin: '1234', lockAfterMinutes: 0);
    final app = AppHarness(tester);
    app.skills.items.add(dart);
    await app.launch();
    await app.enterPin('1234');
    await deleteDart(app);
    await app.background(const Duration(seconds: 2));
    expect(find.text(_lockTitle), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
    for (final digit in '1234'.split('')) {
      await tap(app, find.byKey(ValueKey('pin-key-$digit')));
    }
    expect(undo, findsOneWidget);
    await app.close();
  });

  testWidgets('a failed delete says so and keeps the skill', (tester) async {
    final app = await launch(tester);
    app.skills.deleteFailure = FailureKind.saveFailed;
    await deleteDart(app);
    expect(find.text(l10n.couldNotSave), findsOneWidget);
    expect(find.text('Dart'), findsOneWidget);
    expect(app.skills.deleted, isEmpty);
    await app.close();
  });

  testWidgets('a failed Undo says so and offers it again', (tester) async {
    final app = await launch(tester);
    await deleteDart(app);
    app.skills.restoreFailure = FailureKind.saveFailed;
    await tap(app, undo);
    expect(find.text(l10n.couldNotSave), findsOneWidget);
    expect(undo, findsOneWidget);
    await app.close();
  });

  testWidgets('Reset during Undo erases skills, links and the offer', (
    tester,
  ) async {
    final app = await launch(tester);
    await deleteDart(app);
    app.skills
      ..isUnreadable = true
      ..notifyChanged();
    await app.pumpFrames();
    expect(find.byType(StoredDataError), findsOneWidget);
    await tap(app, find.text(l10n.resetApp));
    await tap(app, find.text(l10n.resetConfirm));
    expect(app.skills.items, isEmpty);
    expect(app.skills.deleted, isEmpty);
    expect(app.skills.links, isEmpty);
    expect(undo, findsNothing);
    await app.close();
  });

  testWidgets('deleting the last skill shows the empty state with Undo', (
    tester,
  ) async {
    final app = await launch(tester, withFigma: false);
    await deleteDart(app);
    expect(find.text(l10n.skillsEmptyTitle), findsOneWidget);
    expect(undo, findsOneWidget);
    await app.close();
  });
}
