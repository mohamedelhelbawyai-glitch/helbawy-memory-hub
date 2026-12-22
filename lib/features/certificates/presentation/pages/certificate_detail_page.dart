import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/clock.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../navigation/app_routes.dart';
import '../../../../shared/widgets/item_gone.dart';
import '../../../../shared/widgets/layout/app_page.dart';
import '../../../../shared/widgets/stored_data_error.dart';
import '../bloc/certificate_detail_cubit.dart';
import '../widgets/certificate_delete_dialog.dart';
import '../widgets/certificate_detail_actions.dart';
import '../widgets/certificate_detail_view.dart';
import '../widgets/certificate_pdf_views.dart';
import '../widgets/certificates_skeleton.dart';

class CertificateDetailPage extends StatelessWidget {
  const CertificateDetailPage({
    super.key,
    required this.clock,
    this.pdfViews = const CertificatePdfViews(),
  });

  final Clock clock;
  final CertificatePdfViews pdfViews;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppPage(
      appBar: AppBar(
        title: Text(l10n.certTitle),
        actions: [
          CertificateDetailActions(
            onEdit: (id) => context.go(AppRoutes.certificateEdit(id)),
            onDelete: (id) => _delete(context, id),
          ),
        ],
      ),
      children: [
        BlocConsumer<CertificateDetailCubit, CertificateDetailState>(
          listenWhen: _hasNewFailure,
          listener: _reportFailure,
          builder: (context, state) => switch (state) {
            CertificateDetailInitialState() ||
            CertificateDetailLoadingState() => const CertificatesSkeleton(),
            CertificateDetailNotFoundState() => const ItemGone(
              backRoute: AppRoutes.certificates,
            ),
            CertificateDetailErrorState() => StoredDataError(
              onRetry: context.read<CertificateDetailCubit>().load,
            ),
            CertificateDetailLoadedState(:final detail) =>
              CertificateDetailView(
                detail: detail,
                clock: clock,
                pdfViews: pdfViews,
                onOpenFile: () => context.go(
                  AppRoutes.certificateFile(detail.certificate.id),
                ),
                onShare: context.read<CertificateDetailCubit>().share,
                onOpenLink: context.read<CertificateDetailCubit>().openLink,
                onUnreadable: context
                    .read<CertificateDetailCubit>()
                    .reportUnreadable,
              ),
          },
        ),
      ],
    );
  }

  Future<void> _delete(BuildContext context, int id) async {
    final isDeleted = await deleteAfterConfirming(context, id);
    if (isDeleted && context.mounted) context.go(AppRoutes.certificates);
  }

  bool _hasNewFailure(
    CertificateDetailState before,
    CertificateDetailState after,
  ) =>
      before is CertificateDetailLoadedState &&
      after is CertificateDetailLoadedState &&
      after.actionFailureCount > before.actionFailureCount;

  void _reportFailure(BuildContext context, CertificateDetailState state) {
    if (state is! CertificateDetailLoadedState) return;
    final l10n = AppLocalizations.of(context);
    final message = switch (state.failedAction) {
      CertificateAction.share => l10n.shareFailed,
      CertificateAction.favorite => l10n.couldNotSave,
      _ => l10n.linkFailed,
    };
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
