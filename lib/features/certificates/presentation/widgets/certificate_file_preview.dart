import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/theme_context.dart';
import '../../domain/entities/certificate_file.dart';
import 'certificate_image.dart';
import 'certificate_pdf_views.dart';

/// The image, or the first page of the PDF; a tap opens it full screen.
class CertificateFilePreview extends StatelessWidget {
  const CertificateFilePreview({
    super.key,
    required this.file,
    required this.path,
    required this.pdfViews,
    required this.onOpen,
    required this.onUnreadable,
  });

  final CertificateFile file;
  final String path;
  final CertificatePdfViews pdfViews;
  final VoidCallback onOpen;
  final VoidCallback onUnreadable;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: AppLocalizations.of(context).filePreview,
      child: Material(
        color: context.colors.card,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: context.colors.borderStrong),
          borderRadius: AppRadius.mediumAll,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onOpen,
          child: SizedBox(
            height: AppSizes.filePreviewHeight,
            width: double.infinity,
            child: file.kind == CertificateFileKind.pdf
                ? pdfViews.preview(path: path, onUnreadable: onUnreadable)
                : CertificateImage(
                    path: path,
                    decodeHeight: AppSizes.filePreviewHeight,
                    onUnreadable: onUnreadable,
                  ),
          ),
        ),
      ),
    );
  }
}
