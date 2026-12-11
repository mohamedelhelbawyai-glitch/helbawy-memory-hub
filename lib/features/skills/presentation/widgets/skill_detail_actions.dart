import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../../../utils/assets/app_assets_icons.dart';
import '../bloc/skill_detail_cubit.dart';
import 'skill_favorite_button.dart';

/// The star, Edit and Delete in the app bar, once there is a skill to act on.
class SkillDetailActions extends StatelessWidget {
  const SkillDetailActions({
    super.key,
    required this.onEdit,
    required this.onDelete,
  });

  final ValueChanged<int> onEdit;
  final ValueChanged<int> onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<SkillDetailCubit, SkillDetailState>(
      builder: (context, state) {
        if (state is! SkillDetailLoadedState) return const SizedBox.shrink();
        final skill = state.detail.skill;
        return Row(
          children: [
            SkillFavoriteButton(
              isFavorite: skill.isFavorite,
              onPressed: context.read<SkillDetailCubit>().toggleFavorite,
            ),
            IconButton(
              tooltip: l10n.editAction,
              onPressed: () => onEdit(skill.id),
              icon: const AppIcon(AppAssetsIcons.pencil),
            ),
            IconButton(
              tooltip: l10n.deleteAction,
              onPressed: () => onDelete(skill.id),
              icon: const AppIcon(AppAssetsIcons.trash2),
            ),
          ],
        );
      },
    );
  }
}
