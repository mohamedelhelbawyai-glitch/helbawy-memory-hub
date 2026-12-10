import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/clock.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/goal_overview/domain/entities/goal_status.dart';
import '../../../../shared/widgets/command_header.dart';
import '../../../../shared/widgets/layout/app_page.dart';
import '../../../../shared/widgets/today_builder.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../bloc/goals_list_cubit.dart';
import '../widgets/goal_status_request_listener.dart';
import '../widgets/goals_list_view.dart';

class GoalsListPage extends StatelessWidget {
  const GoalsListPage({
    super.key,
    required this.clock,
    required this.statusRequest,
  });

  final Clock clock;

  /// The tab asked for by the address, after a new goal is saved.
  final ({GoalStatus status, int goalId})? statusRequest;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<GoalsListCubit>();
    return BlocListener<GoalsListCubit, GoalsListState>(
      listenWhen: _hasNewFailure,
      listener: _reportFailure,
      child: AppPage(
        appBar: AppBar(title: Text(l10n.goalsTitle)),
        sectionSpacing: AppSpacing.s16,
        children: [
          CommandHeader(
            command: 'ls goals/',
            title: l10n.goalsTitle,
            subtitle: l10n.goalsTagline,
          ),
          GoalStatusRequestListener(
            request: statusRequest,
            child: TodayBuilder(
              clock: clock,
              builder: (context, today) =>
                  BlocBuilder<GoalsListCubit, GoalsListState>(
                    builder: (context, state) => GoalsListView(
                      state: state,
                      today: today,
                      onRetry: cubit.load,
                      onSelectStatus: cubit.selectStatus,
                      onToggleFavorite: cubit.toggleFavorite,
                    ),
                  ),
            ),
          ),
        ],
      ),
    );
  }

  bool _hasNewFailure(GoalsListState before, GoalsListState after) =>
      before is GoalsListLoadedState &&
      after is GoalsListLoadedState &&
      after.actionFailureCount > before.actionFailureCount;

  void _reportFailure(BuildContext context, GoalsListState state) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).couldNotSave)),
      );
  }
}
