import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/clock.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../navigation/app_routes.dart';
import '../../../../shared/widgets/item_gone.dart';
import '../../../../shared/widgets/layout/app_page.dart';
import '../../../../shared/widgets/stored_data_error.dart';
import '../../../../shared/widgets/today_builder.dart';
import '../bloc/goal_detail_cubit.dart';
import '../widgets/goal_delete_dialog.dart';
import '../widgets/goal_detail_actions.dart';
import '../widgets/goal_detail_view.dart';
import '../widgets/goal_questions.dart';
import '../widgets/goals_skeleton.dart';

/// One goal. A failed change says so; a change that reaches 100% asks
/// whether the goal is done. A deleted goal leaves for the list.
class GoalDetailPage extends StatelessWidget {
  const GoalDetailPage({super.key, required this.clock});
  final Clock clock;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppPage(
      appBar: AppBar(
        title: Text(l10n.goalsTitle),
        actions: [
          GoalDetailActions(
            onEdit: (id) => context.go(AppRoutes.goalEdit(id)),
            onDelete: (id) => _delete(context, id),
          ),
        ],
      ),
      children: [
        BlocListener<GoalDetailCubit, GoalDetailState>(
          listenWhen: _hasNewDoneQuestion,
          listener: _askToMarkDone,
          child: BlocConsumer<GoalDetailCubit, GoalDetailState>(
            listenWhen: _hasNewFailure,
            listener: _reportFailure,
            builder: (context, state) => switch (state) {
              GoalDetailInitialState() ||
              GoalDetailLoadingState() => const GoalsSkeleton(),
              GoalDetailNotFoundState() => const ItemGone(
                backRoute: AppRoutes.goals,
              ),
              GoalDetailErrorState() => StoredDataError(
                onRetry: context.read<GoalDetailCubit>().load,
              ),
              GoalDetailLoadedState(:final goal) => TodayBuilder(
                clock: clock,
                builder: (context, today) => GoalDetailView(
                  goal: goal,
                  today: today,
                  onProgressSet: context.read<GoalDetailCubit>().setProgress,
                  onMilestoneDone: context
                      .read<GoalDetailCubit>()
                      .setMilestoneDone,
                ),
              ),
            },
          ),
        ),
      ],
    );
  }

  bool _hasNewDoneQuestion(GoalDetailState before, GoalDetailState after) =>
      before is GoalDetailLoadedState &&
      after is GoalDetailLoadedState &&
      after.doneQuestionCount > before.doneQuestionCount;

  Future<void> _askToMarkDone(
    BuildContext context,
    GoalDetailState state,
  ) async {
    final cubit = context.read<GoalDetailCubit>();
    final isDone = await askToMarkDone(context);
    if (isDone && context.mounted && !cubit.isClosed) await cubit.markDone();
  }

  bool _hasNewFailure(GoalDetailState before, GoalDetailState after) =>
      before is GoalDetailLoadedState &&
      after is GoalDetailLoadedState &&
      after.actionFailureCount > before.actionFailureCount;

  void _reportFailure(BuildContext context, GoalDetailState state) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).couldNotSave)),
      );
  }

  Future<void> _delete(BuildContext context, int id) async {
    final isDeleted = await deleteGoalAfterConfirming(context, id);
    if (isDeleted && context.mounted) context.go(AppRoutes.goals);
  }
}
