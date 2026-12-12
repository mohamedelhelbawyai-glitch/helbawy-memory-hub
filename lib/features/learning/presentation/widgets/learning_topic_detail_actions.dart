import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../../../utils/assets/app_assets_icons.dart';
import '../bloc/learning_topic_detail_cubit.dart';
import 'learning_favorite_button.dart';

/// App bar actions for topic detail once the topic is loaded.
class LearningTopicDetailActions extends StatelessWidget {
  const LearningTopicDetailActions({
    super.key,
    required this.onEdit,
    required this.onDelete,
  });

  final ValueChanged<int> onEdit;
  final ValueChanged<int> onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<LearningTopicDetailCubit, LearningTopicDetailState>(
      builder: (context, state) {
        if (state is! LearningTopicDetailLoadedState) {
          return const SizedBox.shrink();
        }
        final topic = state.detail.topic;
        return Row(
          children: [
            LearningFavoriteButton(
              isFavorite: topic.isFavorite,
              onPressed: context
                  .read<LearningTopicDetailCubit>()
                  .toggleFavorite,
            ),
            IconButton(
              tooltip: l10n.editAction,
              onPressed: () => onEdit(topic.id),
              icon: const AppIcon(AppAssetsIcons.pencil),
            ),
            IconButton(
              tooltip: l10n.deleteAction,
              onPressed: () => onDelete(topic.id),
              icon: const AppIcon(AppAssetsIcons.trash2),
            ),
          ],
        );
      },
    );
  }
}
