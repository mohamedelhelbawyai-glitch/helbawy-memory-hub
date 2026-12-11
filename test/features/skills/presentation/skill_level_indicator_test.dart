import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/features/skills/domain/entities/skill_level.dart';
import 'package:my_hub/features/skills/presentation/widgets/skill_level_indicator.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';
import 'package:my_hub/utils/style/theme/app_theme.dart';
import 'package:my_hub/utils/style/theme_context.dart';

void main() {
  Future<void> pumpIndicator(
    WidgetTester tester,
    SkillLevel level, {
    Locale locale = const Locale('en'),
  }) => tester.pumpWidget(
    MaterialApp(
      locale: locale,
      theme: AppTheme.light,
      builder: AppTheme.localized,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: SkillLevelIndicator(level)),
    ),
  );

  /// Whether each segment is filled, from the left edge of the screen.
  List<bool> filledFromLeft(WidgetTester tester) {
    final colors = tester.element(find.byType(SkillLevelIndicator)).colors;
    final segments = find.descendant(
      of: find.byType(SkillLevelIndicator),
      matching: find.byType(DecoratedBox),
    );
    final ordered = segments.evaluate().toList()
      ..sort(
        (a, b) => tester
            .getTopLeft(find.byElementPredicate((it) => it == a))
            .dx
            .compareTo(
              tester.getTopLeft(find.byElementPredicate((it) => it == b)).dx,
            ),
      );
    return [
      for (final element in ordered)
        ((element.widget as DecoratedBox).decoration as BoxDecoration).color ==
            colors.primary,
    ];
  }

  for (final (level, filled) in [
    (SkillLevel.beginner, [true, false, false]),
    (SkillLevel.intermediate, [true, true, false]),
    (SkillLevel.advanced, [true, true, true]),
  ]) {
    testWidgets('$level fills ${level.filledSegments} of 3 segments', (
      tester,
    ) async {
      await pumpIndicator(tester, level);

      expect(filledFromLeft(tester), filled);
    });
  }

  testWidgets('fills from the right in Arabic', (tester) async {
    await pumpIndicator(
      tester,
      SkillLevel.beginner,
      locale: const Locale('ar'),
    );

    expect(filledFromLeft(tester), [false, false, true]);
  });

  testWidgets('reads the level name to screen readers', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpIndicator(tester, SkillLevel.beginner);

    expect(find.bySemanticsLabel('Level: Beginner'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('reads the level name in Arabic', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpIndicator(
      tester,
      SkillLevel.advanced,
      locale: const Locale('ar'),
    );

    expect(find.bySemanticsLabel('المستوى: متقدم'), findsOneWidget);
    semantics.dispose();
  });
}
