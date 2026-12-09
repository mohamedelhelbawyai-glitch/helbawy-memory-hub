import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/confirm_dialog.dart';
import '../bloc/note_deletion_cubit.dart';

/// Asks once, then deletes [noteIds]. Completes with whether they were deleted.
Future<bool> deleteNotesAfterConfirming(
  BuildContext context,
  List<int> noteIds,
) async {
  final l10n = AppLocalizations.of(context);
  final deletion = context.read<NoteDeletionCubit>();
  final isConfirmed = await showDestructiveConfirm(
    context,
    title: l10n.notesDeleteManyTitle(noteIds.length),
    body: l10n.deleteBody,
    confirmLabel: l10n.deleteConfirm,
  );
  return isConfirmed && await deletion.delete(noteIds);
}
