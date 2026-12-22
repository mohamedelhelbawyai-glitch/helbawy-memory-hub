import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/list_query/domain/entities/list_sort.dart';
import '../../../../shared/list_query/presentation/widgets/filter_sort_config.dart';
import '../../../../shared/list_query/presentation/widgets/sort_field_label.dart';
import '../../domain/entities/note_type.dart';

/// What "Filter and sort" offers on the Notes list: title, created and
/// updated (a note has no date of its own), and the note type.
FilterSortConfig noteFilterSortConfig(AppLocalizations l10n) =>
    FilterSortConfig(
      sortFields: const [SortField.title, SortField.created, SortField.updated],
      fieldLabel: (field) =>
          sortFieldLabel(l10n, field, dateLabel: l10n.sortFieldUpdated),
      ownLabel: l10n.filterGroupType,
      ownOptions: [
        FilterOption(NoteType.idea.name, l10n.noteTypeIdea),
        FilterOption(NoteType.work.name, l10n.noteTypeWork),
        FilterOption(NoteType.personal.name, l10n.noteTypePersonal),
      ],
    );
