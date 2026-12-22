import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/theme_context.dart';
import '../../../utils/date_format.dart';
import '../../../utils/typed_text_direction.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/tag_pill.dart';
import '../../../widgets/open_tag_pill.dart';
import '../../domain/entities/goal_due.dart';
import '../../domain/entities/goal_summary.dart';
import 'goal_due_badge.dart';
import 'goal_favorite_button.dart';
import 'goal_progress_bar.dart';
import 'goal_status_badge.dart';

/// One goal in a list: title, area and date, progress, status, how near the
/// date is, tags and the star.
class GoalSummaryRow extends StatelessWidget {
  const GoalSummaryRow({
    super.key,
    required this.summary,
    required this.today,
    required this.onTap,
    required this.onToggleFavorite,
  });

  static const _shownTags = 2;

  final GoalSummary summary;

  /// Today's calendar date, for the due badge.
  final DateTime today;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Row(
        spacing: AppSpacing.s12,
        children: [
          Expanded(
            child: _Summary(summary: summary, today: today),
          ),
          GoalFavoriteButton(
            isFavorite: summary.isFavorite,
            onPressed: onToggleFavorite,
          ),
        ],
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.summary, required this.today});

  final GoalSummary summary;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final due = GoalDue.of(
      status: summary.status,
      targetDate: summary.targetDate,
      today: today,
    );
    final hiddenTags = summary.tags.length - GoalSummaryRow._shownTags;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.s4,
      children: [
        Text(
          summary.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textDirection: typedTextDirection(summary.title),
          style: context.typography.title,
        ),
        Text(
          _metaOf(context),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textDirection: typedTextDirection(summary.area ?? ''),
          style: context.typography.caption.copyWith(
            color: context.colors.mutedForeground,
          ),
        ),
        GoalProgressBar(summary.progress),
        Wrap(
          spacing: AppSpacing.s8,
          runSpacing: AppSpacing.s4,
          children: [
            GoalStatusBadge(summary.status),
            if (due != null) GoalDueBadge(due),
            for (final tag in summary.tags.take(GoalSummaryRow._shownTags))
              OpenTagPill(tag),
            if (hiddenTags > 0) TagPill('+$hiddenTags'),
          ],
        ),
      ],
    );
  }

  /// "Area · date", either one alone, or a dash when neither is set.
  String _metaOf(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final area = summary.area;
    final targetDate = summary.targetDate;
    final date = targetDate == null
        ? null
        : formatShortDate(context, targetDate);
    return switch ((area, date)) {
      (final area?, final date?) => l10n.goalAreaAndDate(area, date),
      (final area?, null) => area,
      (null, final date?) => date,
      (null, null) => l10n.goalNoValue,
    };
  }
}
