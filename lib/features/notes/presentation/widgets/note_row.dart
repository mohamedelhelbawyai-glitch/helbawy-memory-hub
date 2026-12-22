import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/utils/date_format.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../../../shared/widgets/tag_pill.dart';
import '../../../../shared/widgets/open_tag_pill.dart';
import '../../../../utils/assets/app_assets_icons.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/theme_context.dart';
import '../../domain/entities/note.dart';
import '../../domain/entities/note_markdown.dart';
import 'note_type_badge.dart';

/// One note in the list: title, a short preview, last update, type and tags.
class NoteRow extends StatelessWidget {
  const NoteRow({
    super.key,
    required this.note,
    required this.onTap,
    required this.onToggleFavorite,
    this.isSelecting = false,
    this.isSelected = false,
    this.onLongPress,
  });

  static const _shownTags = 2;

  final Note note;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;

  /// Whether the list is picking notes, in which case a tap picks this one.
  final bool isSelecting;
  final bool isSelected;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      onLongPress: onLongPress,
      borderColor: isSelected ? context.colors.foreground : null,
      child: Row(
        spacing: AppSpacing.s12,
        children: [
          if (isSelecting) _SelectionMark(isSelected: isSelected),
          Expanded(child: _Summary(note: note)),
          if (!isSelecting)
            _FavoriteButton(note: note, onPressed: onToggleFavorite),
        ],
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.note});

  final Note note;

  @override
  Widget build(BuildContext context) {
    final preview = NoteMarkdown.plainTextPreview(note.body);
    final hiddenTags = note.tags.length - NoteRow._shownTags;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.s4,
      children: [
        Text(
          note.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.typography.title,
        ),
        if (preview.isNotEmpty)
          Text(
            preview,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: context.typography.body,
          ),
        Text(
          formatShortDate(context, note.updatedAt),
          style: context.typography.caption,
        ),
        Wrap(
          spacing: AppSpacing.s8,
          runSpacing: AppSpacing.s4,
          children: [
            NoteTypeBadge(note.type),
            for (final tag in note.tags.take(NoteRow._shownTags))
              OpenTagPill(tag),
            if (hiddenTags > 0) TagPill('+$hiddenTags'),
          ],
        ),
      ],
    );
  }
}

class _FavoriteButton extends StatelessWidget {
  const _FavoriteButton({required this.note, required this.onPressed});

  final Note note;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return IconButton(
      onPressed: onPressed,
      tooltip: note.isFavorite ? l10n.noteFavoriteRemove : l10n.noteFavoriteAdd,
      constraints: const BoxConstraints(
        minWidth: AppSizes.touchTarget,
        minHeight: AppSizes.touchTarget,
      ),
      icon: AppIcon(
        note.isFavorite ? AppAssetsIcons.starFilled : AppAssetsIcons.star,
      ),
    );
  }
}

class _SelectionMark extends StatelessWidget {
  const _SelectionMark({required this.isSelected});

  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Checkbox(value: isSelected, onChanged: null),
    );
  }
}
