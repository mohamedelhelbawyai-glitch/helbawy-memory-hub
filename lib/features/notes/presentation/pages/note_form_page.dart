import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/result.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../navigation/app_routes.dart';
import '../../../../shared/widgets/discard_changes_dialog.dart';
import '../../../../shared/widgets/item_gone.dart';
import '../../../../shared/widgets/layout/app_page.dart';
import '../../../../shared/widgets/saved_snack_bar.dart';
import '../../../../shared/widgets/stored_data_error.dart';
import '../bloc/note_form_bloc.dart';
import '../widgets/note_form_view.dart';
import '../widgets/notes_skeleton.dart';

/// A new or edited note. Back keeps what was written, saving it when there is
/// something to save; Cancel asks before throwing it away.
class NoteFormPage extends StatelessWidget {
  const NoteFormPage({super.key, this.focusBody = false});

  /// Opens with the cursor in Body, as when the owner taps into the text.
  final bool focusBody;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<NoteFormBloc, NoteFormState>(
      listenWhen: _hasNewOutcome,
      listener: _reportOutcome,
      buildWhen: (before, after) =>
          after is! NoteFormSavedState && after is! NoteFormDiscardedState,
      builder: (context, state) => switch (state) {
        NoteFormEditingState() => PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && !state.isSaving) _leave(context, state);
          },
          child: NoteFormView(
            state: state,
            focusBody: focusBody,
            onCancel: () => _cancel(context, state),
          ),
        ),
        NoteFormNotFoundState() => const _EditProblem(
          child: ItemGone(backRoute: AppRoutes.notes),
        ),
        NoteFormLoadErrorState() => _EditProblem(
          child: StoredDataError(
            onRetry: () =>
                context.read<NoteFormBloc>().add(const NoteFormStartedEvent()),
          ),
        ),
        _ => const _EditProblem(child: NotesSkeleton()),
      },
    );
  }

  void _leave(BuildContext context, NoteFormEditingState state) {
    final bloc = context.read<NoteFormBloc>();
    bloc.add(
      state.hasChanges
          ? const NoteFormSaveRequestedEvent()
          : const NoteFormDiscardRequestedEvent(),
    );
  }

  Future<void> _cancel(BuildContext context, NoteFormEditingState state) async {
    final bloc = context.read<NoteFormBloc>();
    final isDiscarding =
        !state.hasChanges || await showDiscardChangesDialog(context);
    if (isDiscarding) bloc.add(const NoteFormDiscardRequestedEvent());
  }

  String _returnRoute(int? noteId) =>
      noteId == null ? AppRoutes.notes : AppRoutes.note(noteId);

  bool _hasNewOutcome(NoteFormState before, NoteFormState after) =>
      switch ((before, after)) {
        (_, NoteFormSavedState()) || (_, NoteFormDiscardedState()) => true,
        (
          NoteFormEditingState(:final saveFailureCount),
          NoteFormEditingState(saveFailureCount: final newCount),
        ) =>
          newCount > saveFailureCount,
        _ => false,
      };

  void _reportOutcome(BuildContext context, NoteFormState state) {
    final messenger = ScaffoldMessenger.of(context);
    switch (state) {
      case NoteFormSavedState():
        messenger
          ..clearSnackBars()
          ..showSnackBar(savedSnackBar(context));
        context.go(_returnRoute(state.noteId));
      case NoteFormDiscardedState(:final returnNoteId):
        context.go(_returnRoute(returnNoteId));
      // The out-of-storage cause has its own banner on the form.
      case NoteFormEditingState(saveFailure: FailureKind.saveFailed):
        messenger
          ..clearSnackBars()
          ..showSnackBar(
            SnackBar(content: Text(AppLocalizations.of(context).couldNotSave)),
          );
      case _:
        break;
    }
  }
}

/// The editor while there is nothing to edit.
class _EditProblem extends StatelessWidget {
  const _EditProblem({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => AppPage(
    appBar: AppBar(title: Text(AppLocalizations.of(context).notesEditTitle)),
    children: [child],
  );
}
