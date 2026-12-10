import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/goal_list_query.dart';

/// The name of [sort] as the owner reads it.
String goalSortLabel(AppLocalizations l10n, GoalSort sort) => switch (sort) {
  GoalSort.recentlyUpdated => l10n.listSortUpdated,
  GoalSort.titleAToZ => l10n.listSortTitle,
  GoalSort.targetDate => l10n.fieldTargetDate,
};
