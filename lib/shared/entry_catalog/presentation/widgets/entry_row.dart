import 'package:flutter/material.dart';

import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/theme_context.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/tag_pill.dart';
import '../../../widgets/open_tag_pill.dart';
import '../../domain/entities/search_hit.dart';
import 'highlighted_text.dart';

/// One search result: title and preview with the matches highlighted, and tags.
class EntryRow extends StatelessWidget {
  const EntryRow({
    super.key,
    required this.hit,
    required this.onTap,
    this.typeLabel,
  });

  static const _shownTags = 3;

  final SearchHit hit;
  final VoidCallback onTap;

  /// The type's name, for rows that are not already under a type header.
  final String? typeLabel;

  @override
  Widget build(BuildContext context) {
    final entry = hit.entry;
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.s4,
        children: [
          HighlightedText(
            entry.title,
            matches: hit.titleMatches,
            style: context.typography.title,
          ),
          if (hit.previewText.isNotEmpty)
            HighlightedText(
              hit.previewText,
              matches: hit.previewMatches,
              style: context.typography.caption.copyWith(
                color: context.colors.mutedForeground,
              ),
            ),
          if (typeLabel case final label?)
            Text(
              label,
              style: context.typography.caption.copyWith(
                color: context.colors.mutedForeground,
              ),
            ),
          if (entry.tags.isNotEmpty)
            Wrap(
              spacing: AppSpacing.s8,
              runSpacing: AppSpacing.s4,
              children: [
                for (final tag in entry.tags.take(_shownTags)) OpenTagPill(tag),
                if (entry.tags.length > _shownTags)
                  TagPill('+${entry.tags.length - _shownTags}'),
              ],
            ),
        ],
      ),
    );
  }
}
