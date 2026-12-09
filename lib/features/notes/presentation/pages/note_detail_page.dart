import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../navigation/app_routes.dart';
import '../../../../shared/widgets/item_gone.dart';
import '../../../../shared/widgets/layout/app_page.dart';
import '../../../../shared/widgets/stored_data_error.dart';
import '../bloc/note_detail_cubit.dart';
import '../widgets/note_delete_dialog.dart';
import '../widgets/note_detail_actions.dart';
import '../widgets/note_detail_view.dart';
import '../widgets/notes_skeleton.dart';

class NoteDetailPage extends StatelessWidget {
  const NoteDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppPage(
      appBar: AppBar(
        title: Text(l10n.notesTitle),
        actions: [
          NoteDetailActions(
            onEdit: (id) => context.go(AppRoutes.noteEdit(id)),
            onDelete: (id) => _delete(context, id),
          ),
        ],
      ),
      children: [
        BlocConsumer<NoteDetailCubit, NoteDetailState>(
          listenWhen: _hasNewFailure,
          listener: _reportFailure,
          builder: (context, state) => switch (state) {
            NoteDetailInitialState() ||
            NoteDetailLoadingState() => const NotesSkeleton(),
            NoteDetailNotFoundState() => const ItemGone(
              backRoute: AppRoutes.notes,
            ),
            NoteDetailErrorState() => StoredDataError(
              onRetry: context.read<NoteDetailCubit>().load,
            ),
            NoteDetailLoadedState(:final note) => NoteDetailView(
              note: note,
              onLinkTap: context.read<NoteDetailCubit>().openLink,
              onEditBody: () =>
                  context.go(AppRoutes.noteEdit(note.id, focusBody: true)),
            ),
          },
        ),
      ],
    );
  }

  Future<void> _delete(BuildContext context, int id) async {
    final isDeleted = await deleteNotesAfterConfirming(context, [id]);
    if (isDeleted && context.mounted) context.go(AppRoutes.notes);
  }

  bool _hasNewFailure(NoteDetailState before, NoteDetailState after) =>
      before is NoteDetailLoadedState &&
      after is NoteDetailLoadedState &&
      after.actionFailureCount > before.actionFailureCount;

  void _reportFailure(BuildContext context, NoteDetailState state) {
    if (state is! NoteDetailLoadedState) return;
    final l10n = AppLocalizations.of(context);
    final message = state.failedAction == NoteDetailAction.favorite
        ? l10n.couldNotSave
        : l10n.linkFailed;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
