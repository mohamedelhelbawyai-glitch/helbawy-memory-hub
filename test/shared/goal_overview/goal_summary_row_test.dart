import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_hub/app/app_locale.dart';
import 'package:my_hub/l10n/generated/app_localizations.dart';
import 'package:my_hub/shared/goal_overview/domain/entities/goal_status.dart';
import 'package:my_hub/shared/goal_overview/domain/entities/goal_summary.dart';
import 'package:my_hub/shared/goal_overview/presentation/widgets/goal_status_label.dart';
import 'package:my_hub/shared/goal_overview/presentation/widgets/goal_summary_row.dart';
import 'package:my_hub/shared/widgets/app_badge.dart';
import 'package:my_hub/utils/style/theme/app_theme.dart';

void main() {
  setUpAll(useWesternDigits);
  final today = DateTime(2026, 12, 5);

  GoalSummary aSummary({
    String title = 'Read 24 books',
    String? area = 'Personal',
    DateTime? targetDate,
    GoalStatus status = GoalStatus.inProgress,
    int progress = 40,
    List<String> tags = const [],
    bool isFavorite = false,
  }) => GoalSummary(
    id: 1,
    title: title,
    area: area,
    targetDate: targetDate,
    status: status,
    progress: progress,
    tags: tags,
    isFavorite: isFavorite,
  );

  Future<void> pumpRow(
    WidgetTester tester,
    GoalSummary summary, {
    Locale locale = const Locale('en'),
    VoidCallback? onTap,
    VoidCallback? onToggleFavorite,
  }) => tester.pumpWidget(
    MaterialApp(
      locale: locale,
      theme: AppTheme.light,
      builder: AppTheme.localized,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: GoalSummaryRow(
          summary: summary,
          today: today,
          onTap: onTap ?? () {},
          onToggleFavorite: onToggleFavorite ?? () {},
        ),
      ),
    ),
  );

  AppBadgeVariant variantOf(WidgetTester tester, String label) =>
      tester.widget<AppBadge>(find.widgetWithText(AppBadge, label)).variant;

  testWidgets('the title stays on one line with an ellipsis', (tester) async {
    await pumpRow(tester, aSummary());
    final title = tester.widget<Text>(find.text('Read 24 books'));
    expect(title.maxLines, 1);
    expect(title.overflow, TextOverflow.ellipsis);
  });

  testWidgets('the meta line shows Personal · 20 Dec 2026', (tester) async {
    await pumpRow(tester, aSummary(targetDate: DateTime(2026, 12, 20)));
    expect(find.text('Personal · 20 Dec 2026'), findsOneWidget);
  });

  testWidgets('the meta line shows Personal', (tester) async {
    await pumpRow(tester, aSummary(area: 'Personal'));
    expect(find.text('Personal'), findsOneWidget);
  });

  testWidgets('the meta line shows 20 Dec 2026', (tester) async {
    await pumpRow(
      tester,
      aSummary(area: null, targetDate: DateTime(2026, 12, 20)),
    );
    expect(find.text('20 Dec 2026'), findsOneWidget);
  });

  testWidgets('the meta line shows —', (tester) async {
    await pumpRow(tester, aSummary(area: null));
    expect(find.text('—'), findsOneWidget);
  });

  testWidgets('progress shows a bar and a percent', (tester) async {
    await pumpRow(tester, aSummary(progress: 40));
    expect(find.text('40%'), findsOneWidget);
    expect(
      tester
          .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
          .value,
      0.4,
    );
  });

  testWidgets('the Planned badge reads Planned', (tester) async {
    await pumpRow(tester, aSummary(status: GoalStatus.planned));
    expect(variantOf(tester, 'Planned'), AppBadgeVariant.neutral);
  });

  testWidgets('the In progress badge reads In progress', (tester) async {
    await pumpRow(tester, aSummary(status: GoalStatus.inProgress));
    expect(variantOf(tester, 'In progress'), AppBadgeVariant.outline);
  });

  testWidgets('the Done badge reads Done', (tester) async {
    await pumpRow(tester, aSummary(status: GoalStatus.done));
    expect(variantOf(tester, 'Done'), AppBadgeVariant.success);
  });

  testWidgets('the Abandoned badge reads Abandoned', (tester) async {
    await pumpRow(tester, aSummary(status: GoalStatus.abandoned));
    expect(variantOf(tester, 'Abandoned'), AppBadgeVariant.neutral);
  });

  testWidgets('a due date shows Due today', (tester) async {
    await pumpRow(tester, aSummary(targetDate: DateTime(2026, 12, 5)));
    expect(variantOf(tester, 'Due today'), AppBadgeVariant.warning);
  });

  testWidgets('a due date shows 1 day left', (tester) async {
    await pumpRow(tester, aSummary(targetDate: DateTime(2026, 12, 6)));
    expect(variantOf(tester, '1 day left'), AppBadgeVariant.warning);
  });

  testWidgets('a due date shows 14 days left', (tester) async {
    await pumpRow(tester, aSummary(targetDate: DateTime(2026, 12, 19)));
    expect(variantOf(tester, '14 days left'), AppBadgeVariant.warning);
  });

  testWidgets('a due date shows 15 days left', (tester) async {
    await pumpRow(tester, aSummary(targetDate: DateTime(2026, 12, 20)));
    expect(variantOf(tester, '15 days left'), AppBadgeVariant.outline);
  });

  testWidgets('a due date shows Overdue', (tester) async {
    await pumpRow(tester, aSummary(targetDate: DateTime(2026, 12, 2)));
    expect(variantOf(tester, 'Overdue'), AppBadgeVariant.destructive);
  });

  testWidgets('a done goal has no due badge', (tester) async {
    await pumpRow(
      tester,
      aSummary(status: GoalStatus.done, targetDate: DateTime(2026, 12, 2)),
    );
    expect(find.text('Overdue'), findsNothing);
  });

  testWidgets('an abandoned goal has no due badge', (tester) async {
    await pumpRow(
      tester,
      aSummary(status: GoalStatus.abandoned, targetDate: DateTime(2026, 12, 2)),
    );
    expect(find.text('Overdue'), findsNothing);
  });

  testWidgets('a goal without a date has no due badge', (tester) async {
    await pumpRow(tester, aSummary());
    expect(find.textContaining('left'), findsNothing);
    expect(find.text('Overdue'), findsNothing);
    expect(find.text('Due today'), findsNothing);
  });

  testWidgets('two tags show, then the rest as a count', (tester) async {
    await pumpRow(tester, aSummary(tags: ['books', 'habit', 'focus', 'year']));
    expect(find.text('books'), findsOneWidget);
    expect(find.text('habit'), findsOneWidget);
    expect(find.text('focus'), findsNothing);
    expect(find.text('+2'), findsOneWidget);
  });

  testWidgets('the star offers to add or remove a favorite', (tester) async {
    await pumpRow(tester, aSummary());
    expect(find.byTooltip('Add to favorites'), findsOneWidget);
    await pumpRow(tester, aSummary(isFavorite: true));
    expect(find.byTooltip('Remove from favorites'), findsOneWidget);
  });

  testWidgets('tapping the star does not open the goal', (tester) async {
    var opened = 0;
    var toggled = 0;
    await pumpRow(
      tester,
      aSummary(),
      onTap: () => opened++,
      onToggleFavorite: () => toggled++,
    );
    await tester.tap(find.byTooltip('Add to favorites'));
    expect(toggled, 1);
    expect(opened, 0);
    await tester.tap(find.text('Read 24 books'));
    expect(opened, 1);
  });

  testWidgets('Arabic shows Arabic labels with Western digits', (tester) async {
    await pumpRow(
      tester,
      aSummary(targetDate: DateTime(2026, 12, 10)),
      locale: const Locale('ar'),
    );
    expect(find.text('قيد التنفيذ'), findsOneWidget);
    expect(find.text('40%'), findsOneWidget);
    expect(find.text('باقي 5 أيام'), findsOneWidget);
  });

  test('goalStatusLabel names every status', () {
    final l10n = lookupAppLocalizations(const Locale('en'));
    expect(GoalStatus.values.map((s) => goalStatusLabel(l10n, s)), [
      'In progress',
      'Planned',
      'Done',
      'Abandoned',
    ]);
  });
}
