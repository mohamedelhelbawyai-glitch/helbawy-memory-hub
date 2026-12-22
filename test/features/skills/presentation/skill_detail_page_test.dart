import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/certificates/presentation/pages/certificate_detail_page.dart';
import 'package:my_hub/features/skills/domain/entities/skill_level.dart';
import 'package:my_hub/features/skills/presentation/widgets/skill_level_indicator.dart';
import 'package:my_hub/features/skills/presentation/widgets/skills_skeleton.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';
import 'package:my_hub/navigation/app_routes.dart';
import 'package:my_hub/shared/widgets/labelled_section.dart';
import 'package:my_hub/shared/widgets/layout/app_navigation_bar.dart';
import 'package:my_hub/shared/widgets/stored_data_error.dart';
import 'package:my_hub/shared/widgets/tag_pill.dart';

import '../../../support/app_harness.dart';
import '../../../support/certificate_fakes.dart';
import '../../../support/fakes.dart';
import '../../../support/skill_fakes.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  GoRouter routerOf(WidgetTester tester) =>
      GoRouter.of(tester.element(find.byType(AppNavigationBar)));

  String pathOf(WidgetTester tester) =>
      routerOf(tester).routerDelegate.currentConfiguration.uri.path;

  Future<AppHarness> openSkill(
    WidgetTester tester, {
    void Function(AppHarness app)? arrange,
    int id = 1,
  }) async {
    seedFinishedOwner();
    final app = AppHarness(tester);
    arrange?.call(app);
    await app.launch();
    routerOf(tester).go(AppRoutes.skills);
    await tester.pumpAndSettle();
    routerOf(tester).go(AppRoutes.skill(id));
    await tester.pumpAndSettle();
    return app;
  }

  /// A skill linked to certificates the Certificates area also holds.
  void linkCertificates(AppHarness app, List<(int, String, String)> linked) {
    for (final (id, title, issuer) in linked) {
      app.certificates.items.add(
        aCertificate(id: id, title: title, issuer: issuer),
      );
    }
    app.skills.links[1] = [
      for (final (id, title, issuer) in linked)
        aCertificateReference(id: id, title: title, issuer: issuer),
    ];
  }

  Finder labelled(String label, String value) => find.descendant(
    of: find.ancestor(
      of: find.text('// $label'),
      matching: find.byType(LabelledSection),
    ),
    matching: find.text(value),
  );

  testWidgets('shows the name, tags and facts', (tester) async {
    final app = await openSkill(
      tester,
      arrange: (app) => app.skills.items.add(
        aSkill(
          name: 'Dart',
          category: 'Programming',
          yearsOfExperience: 3,
          lastUsed: DateTime(2026, 11, 2),
          tags: ['mobile', 'web'],
        ),
      ),
    );

    expect(find.byType(BackButton), findsOneWidget);
    expect(find.text(l10n.skillsTitle), findsNWidgets(2));
    expect(find.text('Dart'), findsOneWidget);
    expect(find.widgetWithText(TagPill, 'mobile'), findsOneWidget);
    expect(labelled(l10n.fieldCategory, 'Programming'), findsWidgets);
    expect(labelled(l10n.fieldYearsOfExperience, '3 years'), findsWidgets);
    expect(labelled(l10n.fieldLastUsed, '2 Nov 2026'), findsWidgets);
    expect(find.byTooltip(l10n.skillFavoriteAdd), findsOneWidget);
    await app.close();
  });

  testWidgets('empty facts and 0 years show a dash', (tester) async {
    final app = await openSkill(
      tester,
      arrange: (app) =>
          app.skills.items.add(aSkill(category: null, yearsOfExperience: 0)),
    );

    expect(find.text(l10n.skillNoValue), findsNWidgets(3));
    expect(find.text('// ${l10n.fieldNotes}'), findsNothing);
    expect(find.text('// ${l10n.skillLinkedCertificates}'), findsNothing);
    await app.close();
  });

  testWidgets('shows the level with its name, and notes when filled', (
    tester,
  ) async {
    final app = await openSkill(
      tester,
      arrange: (app) => app.skills.items.add(
        aSkill(level: SkillLevel.advanced, notes: 'Daily practice'),
      ),
    );

    expect(find.text('// ${l10n.fieldLevel}'), findsOneWidget);
    expect(find.byType(SkillLevelIndicator), findsOneWidget);
    expect(find.text(l10n.skillLevelAdvanced), findsOneWidget);
    expect(find.text('// ${l10n.fieldNotes}'), findsOneWidget);
    expect(find.text('Daily practice'), findsOneWidget);
    await app.close();
  });

  testWidgets('lists linked certificates by title with their issuer', (
    tester,
  ) async {
    final app = await openSkill(
      tester,
      arrange: (app) {
        app.skills.items.add(aSkill());
        linkCertificates(app, [
          (8, 'Kotlin basics', 'Academy'),
          (7, 'Flutter expert', 'Guild'),
        ]);
      },
    );

    expect(find.text('// ${l10n.skillLinkedCertificates}'), findsOneWidget);
    expect(find.text('Guild'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Flutter expert')).dy,
      lessThan(tester.getTopLeft(find.text('Kotlin basics')).dy),
    );
    await app.close();
  });

  testWidgets('a linked certificate opens on top and Back returns', (
    tester,
  ) async {
    final app = await openSkill(
      tester,
      arrange: (app) {
        app.skills.items.add(aSkill(name: 'Dart'));
        linkCertificates(app, [(7, 'Flutter expert', 'Guild')]);
      },
    );

    await app.tap(find.text('Flutter expert'));
    expect(find.byType(CertificateDetailPage), findsOneWidget);

    await app.tap(find.byType(BackButton));
    expect(pathOf(tester), AppRoutes.skill(1));
    expect(find.text('Dart'), findsOneWidget);
    await app.close();
  });

  testWidgets('a linked certificate that is gone says so', (tester) async {
    final app = await openSkill(
      tester,
      arrange: (app) {
        app.skills.items.add(aSkill());
        linkCertificates(app, [(7, 'Flutter expert', 'Guild')]);
      },
    );
    // Gone between showing the skill and the tap, before any change arrives.
    app.certificates.items.clear();

    await app.tap(find.text('Flutter expert'));

    expect(find.text(l10n.goneTitle), findsOneWidget);
    await app.close();
  });

  testWidgets('shows placeholders while reading', (tester) async {
    seedFinishedOwner();
    final app = AppHarness(tester);
    app.skills.items.add(aSkill());
    await app.launch();
    final hold = app.skills.holdReads = Completer<void>();
    routerOf(tester).go(AppRoutes.skill(1));
    await app.pumpFrames();

    expect(find.byType(SkillsSkeleton), findsOneWidget);
    hold.complete();
    await tester.pumpAndSettle();
    await app.close();
  });

  testWidgets('a read failure shows the error and can be retried', (
    tester,
  ) async {
    final app = await openSkill(
      tester,
      arrange: (app) => app.skills
        ..items.add(aSkill(name: 'Dart'))
        ..isUnreadable = true,
    );

    expect(find.byType(StoredDataError), findsOneWidget);
    app.skills.isUnreadable = false;
    await app.tap(find.text(l10n.retry));

    expect(find.text('Dart'), findsOneWidget);
    await app.close();
  });

  testWidgets('a missing skill is gone, with a way back to the list', (
    tester,
  ) async {
    final app = await openSkill(tester, id: 42);

    expect(find.text(l10n.goneTitle), findsOneWidget);
    await app.tap(find.text(l10n.backToList));

    expect(pathOf(tester), AppRoutes.skills);
    await app.close();
  });

  testWidgets('the star toggles and a failure is reported', (tester) async {
    final app = await openSkill(
      tester,
      arrange: (app) => app.skills.items.add(aSkill()),
    );

    await app.tap(find.byTooltip(l10n.skillFavoriteAdd));
    expect(find.byTooltip(l10n.skillFavoriteRemove), findsOneWidget);

    app.skills.favoriteFailure = FailureKind.saveFailed;
    await app.tap(find.byTooltip(l10n.skillFavoriteRemove));

    expect(find.text(l10n.couldNotSave), findsOneWidget);
    expect(find.byTooltip(l10n.skillFavoriteRemove), findsOneWidget);
    await app.close();
  });
}
