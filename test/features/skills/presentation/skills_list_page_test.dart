import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:my_hub/core/result.dart';
import 'package:my_hub/features/skills/domain/entities/skill_level.dart';
import 'package:my_hub/features/skills/presentation/widgets/skill_level_indicator.dart';
import 'package:my_hub/features/skills/presentation/widgets/skill_row.dart';
import 'package:my_hub/features/skills/presentation/widgets/skills_skeleton.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';
import 'package:my_hub/navigation/app_routes.dart';
import 'package:my_hub/shared/widgets/layout/app_navigation_bar.dart';
import 'package:my_hub/shared/widgets/stored_data_error.dart';

import '../../../support/app_harness.dart';
import '../../../support/fakes.dart';
import '../../../support/skill_fakes.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  GoRouter routerOf(WidgetTester tester) =>
      GoRouter.of(tester.element(find.byType(AppNavigationBar)));

  String pathOf(WidgetTester tester) =>
      routerOf(tester).routerDelegate.currentConfiguration.uri.path;

  Future<AppHarness> openList(
    WidgetTester tester, {
    void Function(AppHarness app)? arrange,
  }) async {
    seedFinishedOwner();
    final app = AppHarness(tester);
    arrange?.call(app);
    await app.launch();
    routerOf(tester).go(AppRoutes.skills);
    await tester.pumpAndSettle();
    return app;
  }

  double topOf(WidgetTester tester, String text) =>
      tester.getTopLeft(find.text(text)).dy;

  void expectInOrder(WidgetTester tester, List<String> texts) {
    for (var index = 1; index < texts.length; index++) {
      expect(
        topOf(tester, texts[index - 1]),
        lessThan(topOf(tester, texts[index])),
        reason: '${texts[index - 1]} above ${texts[index]}',
      );
    }
  }

  testWidgets('heads the list and keeps the bottom tabs', (tester) async {
    final app = await openList(
      tester,
      arrange: (app) => app.skills.items.add(aSkill()),
    );

    expect(find.text(l10n.skillsTitle), findsWidgets);
    expect(find.textContaining('ls skills/'), findsOneWidget);
    expect(find.text(l10n.skillsTagline), findsOneWidget);
    expect(find.text(l10n.skillsAdd), findsOneWidget);
    expect(find.byType(AppNavigationBar), findsOneWidget);
    await app.close();
  });

  testWidgets('groups by category A to Z with "No category" last', (
    tester,
  ) async {
    final app = await openList(
      tester,
      arrange: (app) => app.skills.items.addAll([
        aSkill(id: 1, name: 'Writing', category: null),
        aSkill(id: 2, name: 'Dart', category: 'Programming'),
        aSkill(id: 3, name: 'Figma', category: 'Design'),
        aSkill(
          id: 4,
          name: 'Go',
          category: ' programming ',
          updatedAt: DateTime(2026, 11, 1),
        ),
      ]),
    );

    expect(find.text('// Programming'), findsOneWidget);
    expect(find.text('// programming'), findsNothing);
    expectInOrder(tester, [
      '// Design',
      'Figma',
      '// Programming',
      'Dart',
      'Go',
      '// ${l10n.skillNoCategory}',
      'Writing',
    ]);
    await app.close();
  });

  testWidgets('a row shows name, years, level, two tags and the rest', (
    tester,
  ) async {
    final app = await openList(
      tester,
      arrange: (app) => app.skills.items.addAll([
        aSkill(id: 1, name: 'Dart', tags: ['a', 'b', 'c', 'd']),
        aSkill(id: 2, name: 'Go', yearsOfExperience: 1),
        aSkill(id: 3, name: 'Rust', yearsOfExperience: 0),
      ]),
    );

    final dart = find.widgetWithText(SkillRow, 'Dart');
    expect(
      find.descendant(of: dart, matching: find.text('3 years')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: dart, matching: find.byType(SkillLevelIndicator)),
      findsOneWidget,
    );
    for (final shown in ['a', 'b', '+2']) {
      expect(
        find.descendant(of: dart, matching: find.text(shown)),
        findsOneWidget,
      );
    }
    expect(find.descendant(of: dart, matching: find.text('c')), findsNothing);
    expect(
      find.descendant(of: dart, matching: find.text('Programming')),
      findsNothing,
    );
    expect(find.text('1 year'), findsOneWidget);
    final rust = find.widgetWithText(SkillRow, 'Rust');
    expect(
      find.descendant(of: rust, matching: find.textContaining('year')),
      findsNothing,
    );
    final name = tester.widget<Text>(find.text('Dart'));
    expect(name.maxLines, 1);
    expect(name.overflow, TextOverflow.ellipsis);
    await app.close();
  });

  testWidgets('the star toggles without opening the skill', (tester) async {
    final app = await openList(
      tester,
      arrange: (app) => app.skills.items.add(aSkill()),
    );

    await app.tap(find.byTooltip(l10n.skillFavoriteAdd));

    expect(find.byTooltip(l10n.skillFavoriteRemove), findsOneWidget);
    expect(app.skills.items.single.isFavorite, isTrue);
    expect(pathOf(tester), AppRoutes.skills);
    await app.close();
  });

  testWidgets('a star that cannot be saved is put back with a message', (
    tester,
  ) async {
    final app = await openList(
      tester,
      arrange: (app) => app.skills
        ..items.add(aSkill())
        ..favoriteFailure = FailureKind.saveFailed,
    );

    await app.tap(find.byTooltip(l10n.skillFavoriteAdd));

    expect(find.text(l10n.couldNotSave), findsOneWidget);
    expect(find.byTooltip(l10n.skillFavoriteAdd), findsOneWidget);
    await app.close();
  });

  testWidgets('no skills shows the empty state with Add', (tester) async {
    final app = await openList(tester);

    expect(find.text(r'$ ls skills/ → 0'), findsOneWidget);
    expect(find.text(l10n.skillsEmptyTitle), findsOneWidget);
    expect(find.text(l10n.skillsEmptyBody), findsOneWidget);
    expect(find.text(l10n.skillsAdd), findsOneWidget);
    expect(find.text(l10n.listFilterSort), findsNothing);
    await app.close();
  });

  testWidgets('shows placeholders and no Add skill while reading', (
    tester,
  ) async {
    seedFinishedOwner();
    final app = AppHarness(tester);
    await app.launch();
    final hold = app.skills.holdReads = Completer<void>();
    routerOf(tester).go(AppRoutes.skills);
    await app.pumpFrames();

    expect(find.byType(SkillsSkeleton), findsOneWidget);
    expect(find.text(l10n.skillsAdd), findsNothing);
    hold.complete();
    await tester.pumpAndSettle();
    await app.close();
  });

  testWidgets('an unreadable store shows the error, never the empty state', (
    tester,
  ) async {
    final app = await openList(
      tester,
      arrange: (app) => app.skills.isUnreadable = true,
    );

    expect(find.byType(StoredDataError), findsOneWidget);
    expect(find.text(l10n.skillsEmptyTitle), findsNothing);
    expect(find.text(l10n.skillsAdd), findsNothing);
    expect(find.text(l10n.resetApp), findsOneWidget);

    app.skills
      ..isUnreadable = false
      ..items.add(aSkill(name: 'Dart'));
    await app.tap(find.text(l10n.retry));

    expect(find.text('Dart'), findsOneWidget);
    await app.close();
  });

  testWidgets('tapping a row opens the skill and Back keeps the list', (
    tester,
  ) async {
    final app = await openList(
      tester,
      arrange: (app) => app.skills.items.addAll([
        aSkill(id: 1, name: 'Dart', level: SkillLevel.advanced),
        aSkill(id: 2, name: 'Go'),
      ]),
    );

    await app.tap(find.text('Go'));
    expect(pathOf(tester), AppRoutes.skill(2));

    await app.tap(find.byType(BackButton));
    expect(pathOf(tester), AppRoutes.skills);
    expect(find.text('Dart'), findsOneWidget);
    await app.close();
  });

  testWidgets('deleted skills are never listed', (tester) async {
    final app = await openList(
      tester,
      arrange: (app) => app.skills
        ..items.add(aSkill(id: 1, name: 'Dart'))
        ..deleted[2] = aSkill(id: 2, name: 'Gone'),
    );

    expect(find.text('Dart'), findsOneWidget);
    expect(find.text('Gone'), findsNothing);
    await app.close();
  });
}
