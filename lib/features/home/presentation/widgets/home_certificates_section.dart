import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/shimmer_container.dart';
import '../../../../shared/widgets/stored_data_error.dart';
import '../../../../utils/assets/app_assets_icons.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../bloc/home_certificates_cubit.dart';
import 'home_certificates_row.dart';

/// What Home shows of the certificates in each state.
class HomeCertificatesSection extends StatelessWidget {
  const HomeCertificatesSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<HomeCertificatesCubit, HomeCertificatesState>(
      builder: (context, state) => switch (state) {
        HomeCertificatesInitialState() ||
        HomeCertificatesLoadingState() => Semantics(
          label: l10n.loading,
          child: const ShimmerContainer(
            height: AppSizes.listRowMinHeight,
            width: double.infinity,
            borderRadius: AppRadius.medium,
          ),
        ),
        HomeCertificatesEmptyState() => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s24,
          children: [
            AppEmptyState(
              iconPath: AppAssetsIcons.inbox,
              command: r'$ ls ~/memory → 0',
              title: l10n.homeEmptyTitle,
              description: l10n.homeEmptyBody,
            ),
            const HomeCertificatesRow(count: 0),
          ],
        ),
        HomeCertificatesLoadedState(:final count) => HomeCertificatesRow(
          count: count,
        ),
        HomeCertificatesErrorState() => StoredDataError(
          onRetry: context.read<HomeCertificatesCubit>().load,
        ),
      },
    );
  }
}
