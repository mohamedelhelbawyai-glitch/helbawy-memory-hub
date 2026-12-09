import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/shimmer_container.dart';
import '../../../../shared/widgets/stored_data_error.dart';
import '../../../../utils/assets/app_assets_icons.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../bloc/home_certificates_cubit.dart';
import '../bloc/home_notes_cubit.dart';
import 'home_certificates_row.dart';
import 'home_notes_row.dart';

/// What Home shows of the owner's areas, from both counts together.
class HomeAreasSection extends StatelessWidget {
  const HomeAreasSection({super.key});

  @override
  Widget build(BuildContext context) {
    final certificates = context.watch<HomeCertificatesCubit>().state;
    final notes = context.watch<HomeNotesCubit>().state;
    if (certificates is HomeCertificatesErrorState ||
        notes is HomeNotesErrorState) {
      return StoredDataError(onRetry: () => _retryBoth(context));
    }
    if (_isReading(certificates, notes)) {
      return const _AreaPlaceholders();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s24,
      children: [
        if (certificates is HomeCertificatesEmptyState &&
            notes is HomeNotesEmptyState)
          const _NothingYetBanner(),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s12,
          children: [
            HomeCertificatesRow(count: _certificateCount(certificates)),
            HomeNotesRow(count: _noteCount(notes)),
          ],
        ),
      ],
    );
  }

  bool _isReading(HomeCertificatesState certificates, HomeNotesState notes) =>
      certificates is HomeCertificatesInitialState ||
      certificates is HomeCertificatesLoadingState ||
      notes is HomeNotesInitialState ||
      notes is HomeNotesLoadingState;

  int _certificateCount(HomeCertificatesState state) =>
      state is HomeCertificatesLoadedState ? state.count : 0;

  int _noteCount(HomeNotesState state) =>
      state is HomeNotesLoadedState ? state.count : 0;

  void _retryBoth(BuildContext context) {
    context.read<HomeCertificatesCubit>().load();
    context.read<HomeNotesCubit>().load();
  }
}

class _AreaPlaceholders extends StatelessWidget {
  const _AreaPlaceholders();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: AppLocalizations.of(context).loading,
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s12,
        children: [
          ShimmerContainer(
            height: AppSizes.listRowMinHeight,
            width: double.infinity,
            borderRadius: AppRadius.medium,
          ),
          ShimmerContainer(
            height: AppSizes.listRowMinHeight,
            width: double.infinity,
            borderRadius: AppRadius.medium,
          ),
        ],
      ),
    );
  }
}

class _NothingYetBanner extends StatelessWidget {
  const _NothingYetBanner();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppEmptyState(
      iconPath: AppAssetsIcons.inbox,
      command: r'$ ls ~/memory → 0',
      title: l10n.homeEmptyTitle,
      description: l10n.homeEmptyBody,
    );
  }
}
