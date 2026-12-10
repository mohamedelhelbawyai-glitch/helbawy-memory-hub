import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../shared/goal_overview/domain/entities/goal_status.dart';
import '../bloc/goals_list_cubit.dart';

/// Selects the tab asked for by the address when it opens and whenever the
/// request changes, for example after saving a new goal.
class GoalStatusRequestListener extends StatefulWidget {
  const GoalStatusRequestListener({
    super.key,
    required this.request,
    required this.child,
  });

  final ({GoalStatus status, int goalId})? request;
  final Widget child;

  @override
  State<GoalStatusRequestListener> createState() =>
      _GoalStatusRequestListenerState();
}

class _GoalStatusRequestListenerState extends State<GoalStatusRequestListener> {
  @override
  void initState() {
    super.initState();
    _select();
  }

  @override
  void didUpdateWidget(GoalStatusRequestListener oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.request != oldWidget.request) _select();
  }

  void _select() {
    final request = widget.request;
    if (request != null) {
      context.read<GoalsListCubit>().selectStatus(request.status);
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
