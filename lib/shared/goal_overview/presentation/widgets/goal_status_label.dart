import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/entities/goal_status.dart';

/// The name of [status] as the owner reads it.
String goalStatusLabel(AppLocalizations l10n, GoalStatus status) =>
    switch (status) {
      GoalStatus.inProgress => l10n.goalStatusInProgress,
      GoalStatus.planned => l10n.goalStatusPlanned,
      GoalStatus.done => l10n.goalStatusDone,
      GoalStatus.abandoned => l10n.goalStatusAbandoned,
    };
