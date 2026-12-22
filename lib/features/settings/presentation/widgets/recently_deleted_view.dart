import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/entry_catalog/domain/entities/entry_ref.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/inline_problem.dart';
import '../../../../shared/widgets/shimmer_container.dart';
import '../../../../shared/widgets/stored_data_error.dart';
import '../../../../utils/assets/app_assets_icons.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../bloc/recently_deleted_cubit.dart';
import 'deleted_entry_tile.dart';

/// Maps the Recently Deleted state to what is shown under the heading.
class RecentlyDeletedView extends StatelessWidget {
  const RecentlyDeletedView({
    super.key,
    required this.state,
    required this.onRetry,
    required this.onRestore,
    required this.onDeletePermanently,
  });

  static const _placeholderRows = 3;

  final RecentlyDeletedState state;
  final VoidCallback onRetry;
  final ValueChanged<EntryRef> onRestore;
  final ValueChanged<EntryRef> onDeletePermanently;

  @override
  Widget build(BuildContext context) => switch (state) {
    RecentlyDeletedInitialState() ||
    RecentlyDeletedLoadingState() => const _Placeholders(),
    RecentlyDeletedErrorState() => StoredDataError(onRetry: onRetry),
    final RecentlyDeletedLoadedState loaded when loaded.isEmpty =>
      const _NothingDeleted(),
    final RecentlyDeletedLoadedState loaded => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s12,
      children: [
        if (loaded.hasBanner)
          InlineProblem(AppLocalizations.of(context).recentlyDeletedFailed),
        for (final entry in loaded.entries)
          DeletedEntryTile(
            key: ValueKey(entry.ref),
            entry: entry,
            daysLeft: loaded.daysLeft(entry),
            onRestore: () => onRestore(entry.ref),
            onDeletePermanently: () => onDeletePermanently(entry.ref),
          ),
      ],
    ),
  };
}

class _Placeholders extends StatelessWidget {
  const _Placeholders();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: AppLocalizations.of(context).loading,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s8,
        children: [
          for (var row = 0; row < RecentlyDeletedView._placeholderRows; row++)
            const ShimmerContainer(
              height: AppSizes.listRowMinHeight,
              width: double.infinity,
              borderRadius: AppRadius.medium,
            ),
        ],
      ),
    );
  }
}

class _NothingDeleted extends StatelessWidget {
  const _NothingDeleted();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppEmptyState(
      iconPath: AppAssetsIcons.trash2,
      title: l10n.recentlyDeletedEmptyTitle,
      description: l10n.recentlyDeletedEmptyBody,
    );
  }
}
