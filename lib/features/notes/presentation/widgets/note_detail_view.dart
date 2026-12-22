import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/utils/date_format.dart';
import '../../../../shared/widgets/section_caption.dart';
import '../../../../shared/widgets/open_tag_pill.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/theme_context.dart';
import '../../domain/entities/note.dart';
import 'note_markdown_view.dart';
import 'note_type_badge.dart';

/// Every filled value of a note; an empty body is left out.
class NoteDetailView extends StatelessWidget {
  const NoteDetailView({
    super.key,
    required this.note,
    required this.onLinkTap,
    required this.onEditBody,
  });

  final Note note;
  final void Function(Uri uri) onLinkTap;
  final VoidCallback onEditBody;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s24,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.s8,
          children: [
            NoteTypeBadge(note.type),
            SectionCaption(l10n.notesTitle),
            Text(note.title, style: context.typography.h3),
            if (note.tags.isNotEmpty)
              Wrap(
                spacing: AppSpacing.s8,
                runSpacing: AppSpacing.s8,
                children: [for (final tag in note.tags) OpenTagPill(tag)],
              ),
            Text(
              l10n.noteDates(
                formatShortDate(context, note.createdAt),
                formatShortDate(context, note.updatedAt),
              ),
              style: context.typography.caption,
            ),
          ],
        ),
        GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: onEditBody,
          child: NoteMarkdownView(markdown: note.body, onLinkTap: onLinkTap),
        ),
      ],
    );
  }
}
