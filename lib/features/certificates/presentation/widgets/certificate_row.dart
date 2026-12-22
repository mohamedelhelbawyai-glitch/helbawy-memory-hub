import 'package:flutter/material.dart';

import '../../../../shared/utils/date_format.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/tag_pill.dart';
import '../../../../shared/widgets/open_tag_pill.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/theme_context.dart';
import '../../domain/entities/certificate.dart';
import '../../domain/entities/certificate_status.dart';
import 'certificate_file_tile.dart';
import 'certificate_status_badge.dart';

class CertificateRow extends StatelessWidget {
  const CertificateRow({
    super.key,
    required this.certificate,
    required this.today,
    this.onTap,
  });

  static const _shownTags = 2;

  final Certificate certificate;
  final DateTime today;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final file = certificate.file;
    final tags = certificate.tags;
    final hidden = tags.length - _shownTags;
    return AppCard(
      onTap: onTap,
      child: Row(
        spacing: AppSpacing.s12,
        children: [
          if (file != null) CertificateFileTile(file),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.s4,
              children: [
                Text(
                  certificate.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.typography.title,
                ),
                Text(
                  certificate.issuer,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.typography.caption,
                ),
                Text(
                  formatShortDate(context, certificate.issueDate),
                  style: context.typography.caption,
                ),
                Wrap(
                  spacing: AppSpacing.s8,
                  runSpacing: AppSpacing.s4,
                  children: [
                    CertificateStatusBadge(
                      CertificateStatus.of(
                        certificate.expiryDate,
                        today: today,
                      ),
                    ),
                    for (final tag in tags.take(_shownTags)) OpenTagPill(tag),
                    if (hidden > 0) TagPill('+$hidden'),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
