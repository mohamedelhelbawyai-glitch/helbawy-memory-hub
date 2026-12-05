import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../../../utils/assets/app_assets_icons.dart';
import '../bloc/certificate_viewer_cubit.dart';
import '../widgets/certificate_pdf_views.dart';
import '../widgets/certificate_viewer_body.dart';

/// The attached file full screen, above the tabs.
class CertificateViewerPage extends StatelessWidget {
  const CertificateViewerPage({
    super.key,
    this.pdfViews = const CertificatePdfViews(),
  });

  final CertificatePdfViews pdfViews;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CertificateViewerCubit, CertificateViewerState>(
      builder: (context, state) => Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: AppLocalizations.of(context).viewerClose,
            onPressed: () => context.pop(),
            icon: const AppIcon(AppAssetsIcons.x),
          ),
          title: switch (state) {
            CertificateViewerReadyState(:final file) => _FileTitle(file.name),
            CertificateViewerUnreadableState(:final fileName?) => _FileTitle(
              fileName,
            ),
            _ => null,
          },
        ),
        body: SafeArea(
          child: CertificateViewerBody(state: state, pdfViews: pdfViews),
        ),
      ),
    );
  }
}

class _FileTitle extends StatelessWidget {
  const _FileTitle(this.name);

  final String name;

  @override
  Widget build(BuildContext context) => Text(
    name,
    overflow: TextOverflow.ellipsis,
    textDirection: TextDirection.ltr,
  );
}
