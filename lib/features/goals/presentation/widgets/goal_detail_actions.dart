import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/goal_overview/presentation/widgets/goal_favorite_button.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../../../utils/assets/app_assets_icons.dart';
import '../bloc/goal_detail_cubit.dart';

/// The star, Edit and Delete in the app bar, once there is a goal to act on.
class GoalDetailActions extends StatelessWidget {
  const GoalDetailActions({
    super.key,
    required this.onEdit,
    required this.onDelete,
  });

  final ValueChanged<int> onEdit;
  final ValueChanged<int> onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<GoalDetailCubit, GoalDetailState>(
      builder: (context, state) {
        if (state is! GoalDetailLoadedState) return const SizedBox.shrink();
        final goal = state.goal;
        return Row(
          children: [
            GoalFavoriteButton(
              isFavorite: goal.isFavorite,
              onPressed: context.read<GoalDetailCubit>().toggleFavorite,
            ),
            IconButton(
              tooltip: l10n.editAction,
              onPressed: () => onEdit(goal.id),
              icon: const AppIcon(AppAssetsIcons.pencil),
            ),
            IconButton(
              tooltip: l10n.deleteAction,
              onPressed: () => onDelete(goal.id),
              icon: const AppIcon(AppAssetsIcons.trash2),
            ),
          ],
        );
      },
    );
  }
}
