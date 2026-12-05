import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../utils/style/theme_context.dart';
import '../../domain/entities/certificate_file.dart';
import 'certificate_file_labels.dart';

/// A file's name, type and size. The name reads left to right everywhere.
class CertificateFileName extends StatelessWidget {
  const CertificateFileName(this.file, {super.key});

  final CertificateFile file;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          file.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textDirection: TextDirection.ltr,
          style: context.typography.body,
        ),
        Text(
          file.summary(AppLocalizations.of(context)),
          style: context.typography.caption,
        ),
      ],
    );
  }
}
