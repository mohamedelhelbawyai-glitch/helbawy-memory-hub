import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/theme_context.dart';
import 'certificate_pdf_views.dart';

/// A PDF with the number of the page in view.
class CertificatePdfPages extends StatefulWidget {
  const CertificatePdfPages({
    super.key,
    required this.path,
    required this.pdfViews,
    required this.onUnreadable,
  });

  final String path;
  final CertificatePdfViews pdfViews;
  final VoidCallback onUnreadable;

  @override
  State<CertificatePdfPages> createState() => _CertificatePdfPagesState();
}

class _CertificatePdfPagesState extends State<CertificatePdfPages> {
  (int, int)? _position;

  /// The PDF view may report while it is being built.
  void _showPage(int page, int total) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _position = (page, total));
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  @override
  Widget build(BuildContext context) {
    final position = _position;
    return Column(
      children: [
        Expanded(
          child: widget.pdfViews.pages(
            path: widget.path,
            onPageShown: _showPage,
            onUnreadable: widget.onUnreadable,
          ),
        ),
        if (position != null)
          Padding(
            padding: const EdgeInsets.all(AppSpacing.s8),
            child: Text(
              AppLocalizations.of(context).viewerPage(position.$1, position.$2),
              style: context.typography.caption,
            ),
          ),
      ],
    );
  }
}
