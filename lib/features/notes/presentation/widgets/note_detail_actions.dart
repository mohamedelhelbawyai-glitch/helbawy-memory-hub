import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../../../utils/assets/app_assets_icons.dart';
import '../bloc/note_detail_cubit.dart';

/// Favorite, Edit and Delete in the app bar, once there is a note to act on.
class NoteDetailActions extends StatelessWidget {
  const NoteDetailActions({
    super.key,
    required this.onEdit,
    required this.onDelete,
  });

  final ValueChanged<int> onEdit;
  final ValueChanged<int> onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<NoteDetailCubit, NoteDetailState>(
      builder: (context, state) {
        if (state is! NoteDetailLoadedState) return const SizedBox.shrink();
        final note = state.note;
        return Row(
          children: [
            IconButton(
              tooltip: note.isFavorite
                  ? l10n.noteFavoriteRemove
                  : l10n.noteFavoriteAdd,
              onPressed: context.read<NoteDetailCubit>().toggleFavorite,
              icon: AppIcon(
                note.isFavorite
                    ? AppAssetsIcons.starFilled
                    : AppAssetsIcons.star,
              ),
            ),
            IconButton(
              tooltip: l10n.editAction,
              onPressed: () => onEdit(note.id),
              icon: const AppIcon(AppAssetsIcons.pencil),
            ),
            IconButton(
              tooltip: l10n.deleteAction,
              onPressed: () => onDelete(note.id),
              icon: const AppIcon(AppAssetsIcons.trash2),
            ),
          ],
        );
      },
    );
  }
}
