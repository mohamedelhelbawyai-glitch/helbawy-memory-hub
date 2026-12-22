import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../navigation/app_routes.dart';
import '../../../../shared/entry_catalog/domain/entities/indexed_entry.dart';
import '../../../../shared/entry_catalog/domain/entities/search_hit.dart';
import '../../../../shared/entry_catalog/presentation/widgets/entry_row.dart';
import '../../../../shared/entry_catalog/presentation/widgets/entry_type_label.dart';
import '../../../../shared/widgets/labelled_section.dart';
import '../../../../shared/widgets/shimmer_container.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/theme_context.dart';
import '../bloc/home_favorites_cubit.dart';

/// Starred entries of every type, newest updated first. When the entries
/// cannot be read the areas above already say so, so nothing shows here.
class HomeFavoritesSection extends StatelessWidget {
  const HomeFavoritesSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<HomeFavoritesCubit, HomeFavoritesState>(
      builder: (context, state) => switch (state) {
        HomeFavoritesInitialState() ||
        HomeFavoritesErrorState() => const SizedBox.shrink(),
        HomeFavoritesLoadingState() => LabelledSection(
          label: l10n.favoritesTitle,
          child: Semantics(
            label: l10n.loading,
            child: const ShimmerContainer(
              height: AppSizes.listRowMinHeight,
              width: double.infinity,
              borderRadius: AppRadius.medium,
            ),
          ),
        ),
        HomeFavoritesEmptyState() => LabelledSection(
          label: l10n.favoritesTitle,
          child: Text(
            l10n.favoritesEmpty,
            style: context.typography.bodySmall.copyWith(
              color: context.colors.mutedForeground,
            ),
          ),
        ),
        HomeFavoritesLoadedState(:final entries) => LabelledSection(
          label: l10n.favoritesTitle,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.s12,
            children: [
              for (final entry in entries)
                EntryRow(
                  key: ValueKey(entry.ref),
                  hit: _hitFor(entry),
                  typeLabel: entryTypeName(l10n, entry.ref.type),
                  onTap: () => context.push(
                    AppRoutes.entry(entry.ref.type, entry.ref.id),
                  ),
                ),
            ],
          ),
        ),
      },
    );
  }

  SearchHit _hitFor(IndexedEntry entry) => SearchHit(
    entry: entry,
    titleMatches: const [],
    previewText: entry.preview.replaceAll(RegExp(r'\s+'), ' ').trim(),
    previewMatches: const [],
  );
}
