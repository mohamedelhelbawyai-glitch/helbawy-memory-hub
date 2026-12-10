import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/clock.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../navigation/app_routes.dart';
import '../../../../shared/goal_overview/presentation/widgets/goal_summary_row.dart';
import '../../../../shared/widgets/labelled_section.dart';
import '../../../../shared/widgets/today_builder.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../bloc/home_goals_in_progress_cubit.dart';

/// Up to three goals in progress under the areas. Nothing while there are
/// none, or while they are read or cannot be read: the areas show that.
class HomeGoalsInProgressSection extends StatelessWidget {
  const HomeGoalsInProgressSection({super.key, required this.clock});

  final Clock clock;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<HomeGoalsInProgressCubit, HomeGoalsInProgressState>(
      listenWhen: _hasNewFailure,
      listener: _reportFailure,
      builder: (context, state) => switch (state) {
        HomeGoalsInProgressLoadedState(:final goals) => LabelledSection(
          label: AppLocalizations.of(context).goalsInProgressTitle,
          child: TodayBuilder(
            clock: clock,
            builder: (context, today) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.s12,
              children: [
                for (final goal in goals)
                  GoalSummaryRow(
                    key: ValueKey(goal.id),
                    summary: goal,
                    today: today,
                    onTap: () => context.push(AppRoutes.goal(goal.id)),
                    onToggleFavorite: () => context
                        .read<HomeGoalsInProgressCubit>()
                        .toggleFavorite(goal.id),
                  ),
              ],
            ),
          ),
        ),
        _ => const SizedBox.shrink(),
      },
    );
  }

  bool _hasNewFailure(
    HomeGoalsInProgressState before,
    HomeGoalsInProgressState after,
  ) =>
      before is HomeGoalsInProgressLoadedState &&
      after is HomeGoalsInProgressLoadedState &&
      after.actionFailureCount > before.actionFailureCount;

  void _reportFailure(BuildContext context, HomeGoalsInProgressState state) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).couldNotSave)),
      );
  }
}
