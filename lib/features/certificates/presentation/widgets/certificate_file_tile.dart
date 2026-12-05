import 'package:flutter/material.dart';

import '../../../../shared/widgets/app_icon.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/theme_context.dart';
import '../../domain/entities/certificate_file.dart';
import 'certificate_file_labels.dart';

/// Stands for an attached file by its type, not its content.
class CertificateFileTile extends StatelessWidget {
  const CertificateFileTile(this.file, {super.key});

  final CertificateFile file;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return Container(
      width: AppSizes.fileTileWidth,
      constraints: const BoxConstraints(minHeight: AppSizes.fileTileHeight),
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s4),
      decoration: BoxDecoration(
        color: palette.background,
        border: Border.all(color: palette.borderStrong),
        borderRadius: AppRadius.smallAll,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.s4,
        children: [
          AppIcon(file.iconPath, color: palette.mutedForeground),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              file.typeLabel,
              textDirection: TextDirection.ltr,
              style: context.typography.caption,
            ),
          ),
        ],
      ),
    );
  }
}
