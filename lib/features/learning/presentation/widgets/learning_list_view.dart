import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../navigation/app_routes.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/stored_data_error.dart';
import '../../../../utils/assets/app_assets_icons.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../domain/entities/learning_stage.dart';
import '../../domain/entities/learning_topic.dart';
import '../bloc/learning_list_cubit.dart';
import 'add_topic_button.dart';
import 'learning_filter_button.dart';
import 'learning_filter_chips.dart';
import 'learning_labels.dart';
import 'learning_skeleton.dart';
import 'learning_stage_tabs.dart';
import 'learning_title_order_of.dart';
import 'learning_topic_row.dart';

/// The body of the To learn list for each of its states.
class LearningListView extends StatelessWidget {
  const LearningListView({
    super.key,
    required this.state,
    required this.onRetry,
    required this.onSelectStage,
    required this.onToggleFavorite,
  });

  final LearningListState state;
  final VoidCallback onRetry;
  final ValueChanged<LearningStage> onSelectStage;
  final void Function(int id) onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    return switch (state) {
      LearningListInitialState() ||
      LearningListLoadingState() => const LearningSkeleton(),
      LearningListErrorState() => StoredDataError(onRetry: onRetry),
      final LearningListLoadedState loaded => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s16,
        children: [
          const AddTopicButton(),
          if (!loaded.isEmpty) ...[
            LearningFilterButton(topics: loaded.topics, query: loaded.query),
            if (loaded.query.activeCount > 0)
              LearningFilterChips(
                query: loaded.query,
                tagOptions: loaded.tagOptionsIn(learningTitleOrderOf(context)),
              ),
          ],
          LearningStageTabs(
            selected: loaded.query.stage,
            counts: loaded.counts,
            onSelected: onSelectStage,
          ),
          _body(context, loaded),
        ],
      ),
    };
  }

  /// An empty tab wins over no matches, even with filters.
  Widget _body(BuildContext context, LearningListLoadedState loaded) {
    if (loaded.isEmpty) return const _NoTopics();
    if (loaded.isTabEmpty) return _EmptyTab(stage: loaded.query.stage);
    final shown = loaded.shownIn(learningTitleOrderOf(context));
    if (shown.isEmpty) return const _NoMatches();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s12,
      children: [for (final topic in shown) _row(context, topic)],
    );
  }

  Widget _row(BuildContext context, LearningTopic topic) {
    return LearningTopicRow(
      key: ValueKey(topic.id),
      topic: topic,
      onTap: () => context.go(AppRoutes.learningTopic(topic.id)),
      onToggleFavorite: () => onToggleFavorite(topic.id),
    );
  }
}

class _NoTopics extends StatelessWidget {
  const _NoTopics();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppEmptyState(
      iconPath: AppAssetsIcons.inbox,
      command: r'$ ls learning/ → 0',
      title: l10n.learningEmptyTitle,
      description: l10n.learningEmptyBody,
    );
  }
}

class _EmptyTab extends StatelessWidget {
  const _EmptyTab({required this.stage});

  final LearningStage stage;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppEmptyState(
      iconPath: AppAssetsIcons.inbox,
      title: l10n.learningTabSummary(learningStageLabel(l10n, stage), 0),
      description: l10n.learningEmptyBody,
    );
  }
}

class _NoMatches extends StatelessWidget {
  const _NoMatches();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppEmptyState(
      iconPath: AppAssetsIcons.searchX,
      title: l10n.listNoMatchesTitle,
      description: l10n.learningNoMatchesBody,
      action: OutlinedButton(
        onPressed: () => context.read<LearningListCubit>().clearAll(),
        child: Text(l10n.listClearAll),
      ),
    );
  }
}
