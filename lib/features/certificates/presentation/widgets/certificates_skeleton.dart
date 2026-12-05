import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/shimmer_container.dart';
import '../../../../utils/style/app_dimensions.dart';

/// Placeholder rows while certificates are being read.
class CertificatesSkeleton extends StatelessWidget {
  const CertificatesSkeleton({super.key});

  static const _rows = 3;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: AppLocalizations.of(context).loading,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s8,
        children: [
          for (var row = 0; row < _rows; row++)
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
