import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../../../shared/widgets/inline_problem.dart';
import '../../../../shared/widgets/labelled_section.dart';
import '../../../../utils/assets/app_assets_icons.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/theme_context.dart';
import '../../domain/entities/certificate_detail.dart';
import '../../domain/entities/share_origin.dart';
import 'certificate_file_name.dart';
import 'certificate_file_preview.dart';
import 'certificate_pdf_views.dart';

/// The attached file on the detail screen, whatever its condition.
class CertificateFileSection extends StatelessWidget {
  const CertificateFileSection({
    super.key,
    required this.detail,
    required this.pdfViews,
    required this.onOpen,
    required this.onShare,
    required this.onUnreadable,
  });

  final CertificateDetail detail;
  final CertificatePdfViews pdfViews;
  final VoidCallback onOpen;
  final ValueChanged<ShareOrigin?> onShare;
  final VoidCallback onUnreadable;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final file = detail.certificate.file;
    return LabelledSection(
      label: l10n.filePreview,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s12,
        children: switch (detail.fileCondition) {
          NoFile() => [_NoFileLine(l10n.fileNone)],
          UnavailableFile() => [
            InlineProblem(l10n.fileUnreadable),
            if (file != null) CertificateFileName(file),
          ],
          ReadyFile(:final path) => [
            CertificateFilePreview(
              file: file!,
              path: path,
              pdfViews: pdfViews,
              onOpen: onOpen,
              onUnreadable: onUnreadable,
            ),
            CertificateFileName(file),
            _ShareButton(onShare: onShare),
          ],
        },
      ),
    );
  }
}

class _NoFileLine extends StatelessWidget {
  const _NoFileLine(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: AppSpacing.s8,
      children: [
        AppIcon(AppAssetsIcons.file, color: context.colors.mutedForeground),
        Expanded(child: Text(text, style: context.typography.bodySmall)),
      ],
    );
  }
}

class _ShareButton extends StatelessWidget {
  const _ShareButton({required this.onShare});

  final ValueChanged<ShareOrigin?> onShare;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: () => onShare(_originOf(context)),
      icon: const AppIcon(AppAssetsIcons.share2),
      label: Text(AppLocalizations.of(context).fileShare),
    );
  }

  /// Where the button is, for the share sheet of a large screen.
  ShareOrigin? _originOf(BuildContext context) {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return null;
    final corner = box.localToGlobal(Offset.zero);
    return ShareOrigin(
      left: corner.dx,
      top: corner.dy,
      width: box.size.width,
      height: box.size.height,
    );
  }
}
