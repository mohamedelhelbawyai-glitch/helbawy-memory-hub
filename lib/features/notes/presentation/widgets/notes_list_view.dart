import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../navigation/app_routes.dart';
import '../../../../shared/list_query/presentation/widgets/active_filter_chips.dart';
import '../../../../shared/list_query/presentation/widgets/filter_sort_button.dart';
import '../../../../shared/list_query/presentation/widgets/list_no_matches.dart';
import '../../../../shared/list_query/presentation/widgets/list_search_field.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/stored_data_error.dart';
import '../../../../utils/assets/app_assets_icons.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../../../shared/widgets/swipe_to_delete.dart';
import '../../domain/entities/note.dart';
import '../../domain/entities/note_draft.dart';
import '../bloc/notes_list_cubit.dart';
import 'note_filter_sort_config.dart';
import 'note_row.dart';
import 'notes_skeleton.dart';
import 'unsaved_draft_banner.dart';

/// The body of the list for each of its states.
class NotesListView extends StatelessWidget {
  const NotesListView({
    super.key,
    required this.state,
    required this.onRetry,
    required this.onToggleFavorite,
    required this.onContinueDraft,
    required this.onDiscardDraft,
    required this.onDelete,
    required this.onEnterSelection,
    required this.onToggleSelection,
  });

  final NotesListState state;
  final VoidCallback onRetry;
  final void Function(int id) onToggleFavorite;
  final void Function(NoteDraft draft) onContinueDraft;
  final void Function(NoteDraft draft) onDiscardDraft;
  final void Function(int id) onDelete;
  final void Function(int id) onEnterSelection;
  final void Function(int id) onToggleSelection;

  @override
  Widget build(BuildContext context) {
    return switch (state) {
      NotesListInitialState() ||
      NotesListLoadingState() => const NotesSkeleton(),
      NotesListEmptyState(:final activeDraft) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s16,
        children: [
          const AddNoteButton(),
          ..._banner(activeDraft),
          const _Empty(),
        ],
      ),
      final NotesListLoadedState loaded => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s8,
        children: [
          AddNoteButton(isEnabled: !loaded.isSelecting),
          ..._banner(loaded.activeDraft),
          ..._searchAndFilters(context, loaded),
          if (loaded.shown.isEmpty)
            ListNoMatches(onClearAll: context.read<NotesListCubit>().clearAll)
          else
            for (final note in loaded.shown)
              _row(context, note, loaded.selectedIds, loaded.isSelecting),
        ],
      ),
      NotesListErrorState() => StoredDataError(onRetry: onRetry),
    };
  }

  List<Widget> _searchAndFilters(
    BuildContext context,
    NotesListLoadedState loaded,
  ) {
    final cubit = context.read<NotesListCubit>();
    final config = noteFilterSortConfig(AppLocalizations.of(context));
    final query = loaded.query;
    return [
      ListSearchField(text: query.search, onChanged: cubit.search),
      FilterSortButton(
        config: config,
        filters: query.filters,
        tags: loaded.allTags,
        countFor: (filters) =>
            query.copyWith(filters: filters).select(loaded.notes).length,
        onApplied: cubit.applyFilters,
      ),
      if (query.activeFilterCount > 0)
        ActiveFilterChips(
          config: config,
          filters: query.filters,
          onChanged: cubit.applyFilters,
          onClearAll: cubit.clearFilters,
        ),
    ];
  }

  Widget _row(
    BuildContext context,
    Note note,
    Set<int> selectedIds,
    bool isSelecting,
  ) {
    final row = NoteRow(
      note: note,
      isSelecting: isSelecting,
      isSelected: selectedIds.contains(note.id),
      onTap: () => isSelecting
          ? onToggleSelection(note.id)
          : context.go(AppRoutes.note(note.id)),
      onLongPress: isSelecting ? null : () => onEnterSelection(note.id),
      onToggleFavorite: () => onToggleFavorite(note.id),
    );
    if (isSelecting) return KeyedSubtree(key: ValueKey(note.id), child: row);
    return SwipeToDelete(
      key: ValueKey(note.id),
      onDelete: () => onDelete(note.id),
      child: row,
    );
  }

  List<Widget> _banner(NoteDraft? draft) => [
    if (draft != null)
      UnsavedDraftBanner(
        draft: draft,
        onContinue: () => onContinueDraft(draft),
        onDiscard: () => onDiscardDraft(draft),
      ),
  ];
}

class AddNoteButton extends StatelessWidget {
  const AddNoteButton({super.key, this.isEnabled = true});

  final bool isEnabled;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: isEnabled ? () => context.go(AppRoutes.noteNew) : null,
      child: Text(AppLocalizations.of(context).notesAdd),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppEmptyState(
      iconPath: AppAssetsIcons.notebookPen,
      command: r'$ ls notes/ → 0',
      title: l10n.notesEmptyTitle,
      description: l10n.notesEmptyBody,
    );
  }
}
