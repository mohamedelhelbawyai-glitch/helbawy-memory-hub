import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../navigation/app_routes.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/item_gone.dart';
import '../../../../shared/widgets/shimmer_container.dart';
import '../../../../shared/widgets/stored_data_error.dart';
import '../../../../utils/assets/app_assets_icons.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../domain/entities/certificate_file.dart';
import '../bloc/certificate_viewer_cubit.dart';
import 'certificate_image.dart';
import 'certificate_pdf_pages.dart';
import 'certificate_pdf_views.dart';

class CertificateViewerBody extends StatelessWidget {
  const CertificateViewerBody({
    super.key,
    required this.state,
    required this.pdfViews,
  });

  static const _maxZoom = 8.0;

  final CertificateViewerState state;
  final CertificatePdfViews pdfViews;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CertificateViewerCubit>();
    return switch (state) {
      CertificateViewerLoadingState() => const Center(
        child: ShimmerContainer(height: AppSizes.filePreviewHeight),
      ),
      CertificateViewerReadyState(:final file, :final path)
          when file.kind == CertificateFileKind.pdf =>
        CertificatePdfPages(
          path: path,
          pdfViews: pdfViews,
          onUnreadable: cubit.reportUnreadable,
        ),
      CertificateViewerReadyState(:final path) => InteractiveViewer(
        maxScale: _maxZoom,
        child: SizedBox.expand(
          child: CertificateImage(
            path: path,
            onUnreadable: cubit.reportUnreadable,
          ),
        ),
      ),
      CertificateViewerUnreadableState() => _Message(
        child: AppEmptyState(
          iconPath: AppAssetsIcons.triangleAlert,
          title: AppLocalizations.of(context).fileUnreadable,
        ),
      ),
      CertificateViewerNotFoundState() => const _Message(
        child: ItemGone(backRoute: AppRoutes.certificates),
      ),
      CertificateViewerErrorState() => _Message(
        child: StoredDataError(onRetry: cubit.load),
      ),
    };
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.s16),
      child: child,
    ),
  );
}
