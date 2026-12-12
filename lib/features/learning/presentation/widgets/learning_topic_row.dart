import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/utils/date_format.dart';
import '../../../../shared/utils/typed_text_direction.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/tag_pill.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/theme_context.dart';
import '../../domain/entities/learning_topic.dart';
import 'learning_favorite_button.dart';
import 'learning_priority_badge.dart';

/// One learning topic row: title, link count + review date, priority badge,
/// up to two tags (+N), and the favorite star. Source stays on detail.
class LearningTopicRow extends StatelessWidget {
  const LearningTopicRow({
    super.key,
    required this.topic,
    required this.onTap,
    required this.onToggleFavorite,
  });

  static const _shownTags = 2;

  final LearningTopic topic;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final reviewOn = topic.reviewOn;
    final hiddenTags = topic.tags.length - _shownTags;
    final meta = l10n.learningRowMeta(
      l10n.learningLinkCount(topic.resourceLinks.length),
      reviewOn == null
          ? l10n.learningNoReviewDate
          : formatShortDate(context, reviewOn),
    );
    return AppCard(
      onTap: onTap,
      child: Row(
        spacing: AppSpacing.s12,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.s4,
              children: [
                Text(
                  topic.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textDirection: typedTextDirection(topic.title),
                  style: context.typography.title,
                ),
                Text(
                  meta,
                  style: context.typography.caption.copyWith(
                    color: context.colors.mutedForeground,
                  ),
                ),
                Wrap(
                  spacing: AppSpacing.s8,
                  runSpacing: AppSpacing.s4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    LearningPriorityBadge(topic.priority),
                    for (final tag in topic.tags.take(_shownTags)) TagPill(tag),
                    if (hiddenTags > 0) TagPill('+$hiddenTags'),
                  ],
                ),
              ],
            ),
          ),
          LearningFavoriteButton(
            isFavorite: topic.isFavorite,
            onPressed: onToggleFavorite,
          ),
        ],
      ),
    );
  }
}
