import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../navigation/app_routes.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../../../shared/widgets/command_header.dart';
import '../../../../shared/widgets/discard_changes_dialog.dart';
import '../../../../shared/widgets/layout/app_page.dart';
import '../../../../utils/assets/app_assets_icons.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../domain/entities/note_draft.dart';
import '../bloc/notes_list_cubit.dart';
import '../widgets/note_delete_dialog.dart';
import '../widgets/notes_list_view.dart';

class NotesListPage extends StatelessWidget {
  const NotesListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<NotesListCubit, NotesListState>(
      builder: (context, state) {
        final selection = state is NotesListLoadedState && state.isSelecting
            ? state
            : null;
        return PopScope(
          canPop: selection == null,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) context.read<NotesListCubit>().exitSelection();
          },
          child: AppPage(
            appBar: selection == null
                ? AppBar(title: Text(l10n.notesTitle))
                : _selectionBar(context, selection),
            sectionSpacing: AppSpacing.s16,
            children: [
              CommandHeader(
                command: 'ls notes/',
                title: l10n.notesTitle,
                subtitle: l10n.notesTagline,
              ),
              NotesListView(
                state: state,
                onRetry: context.read<NotesListCubit>().load,
                onToggleFavorite: context.read<NotesListCubit>().toggleFavorite,
                onContinueDraft: (draft) => _continueDraft(context, draft),
                onDiscardDraft: (draft) => _confirmDiscard(context, draft),
                onDelete: (id) => deleteNotesAfterConfirming(context, [id]),
                onEnterSelection: context.read<NotesListCubit>().enterSelection,
                onToggleSelection: context
                    .read<NotesListCubit>()
                    .toggleSelection,
              ),
            ],
          ),
        );
      },
    );
  }

  AppBar _selectionBar(BuildContext context, NotesListLoadedState state) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<NotesListCubit>();
    return AppBar(
      leading: IconButton(
        tooltip: l10n.notesExitSelection,
        onPressed: cubit.exitSelection,
        icon: const AppIcon(AppAssetsIcons.x),
      ),
      title: Text(l10n.notesSelectedCount(state.selectedIds.length)),
      actions: [
        IconButton(
          tooltip: l10n.deleteAction,
          onPressed: () => _deleteSelected(context, state.selectedIds),
          icon: const AppIcon(AppAssetsIcons.trash2),
        ),
      ],
    );
  }

  Future<void> _deleteSelected(BuildContext context, Set<int> ids) async {
    final cubit = context.read<NotesListCubit>();
    final isDeleted = await deleteNotesAfterConfirming(context, ids.toList());
    if (isDeleted) cubit.exitSelection();
  }

  void _continueDraft(BuildContext context, NoteDraft draft) {
    final noteId = draft.noteId;
    context.go(noteId == null ? AppRoutes.noteNew : AppRoutes.noteEdit(noteId));
  }

  Future<void> _confirmDiscard(BuildContext context, NoteDraft draft) async {
    final cubit = context.read<NotesListCubit>();
    if (await showDiscardChangesDialog(context)) {
      await cubit.discardDraft(draft.draftKey);
    }
  }
}
