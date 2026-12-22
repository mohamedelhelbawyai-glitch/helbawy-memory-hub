import 'package:flutter/material.dart';

import '../../../../core/clock.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/labelled_section.dart';
import '../../../../shared/widgets/section_caption.dart';
import '../../../../shared/widgets/open_tag_pill.dart';
import '../../../../shared/widgets/today_builder.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/theme_context.dart';
import '../../domain/entities/certificate_detail.dart';
import '../../domain/entities/certificate_status.dart';
import '../../domain/entities/share_origin.dart';
import 'certificate_facts_card.dart';
import 'certificate_file_section.dart';
import 'certificate_link_row.dart';
import 'certificate_pdf_views.dart';
import 'certificate_status_badge.dart';

/// Every filled value of a certificate; empty ones are left out.
class CertificateDetailView extends StatelessWidget {
  const CertificateDetailView({
    super.key,
    required this.detail,
    required this.clock,
    required this.pdfViews,
    required this.onOpenFile,
    required this.onShare,
    required this.onOpenLink,
    required this.onUnreadable,
  });

  final CertificateDetail detail;
  final Clock clock;
  final CertificatePdfViews pdfViews;
  final VoidCallback onOpenFile;
  final ValueChanged<ShareOrigin?> onShare;
  final VoidCallback onOpenLink;
  final VoidCallback onUnreadable;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final certificate = detail.certificate;
    final link = certificate.verificationLink;
    final description = certificate.description;
    return TodayBuilder(
      clock: clock,
      builder: (context, today) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s24,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.s8,
            children: [
              CertificateStatusBadge(
                CertificateStatus.of(certificate.expiryDate, today: today),
              ),
              SectionCaption(l10n.certTitle),
              Text(certificate.title, style: context.typography.h3),
              if (certificate.tags.isNotEmpty)
                Wrap(
                  spacing: AppSpacing.s8,
                  runSpacing: AppSpacing.s8,
                  children: [
                    for (final tag in certificate.tags) OpenTagPill(tag),
                  ],
                ),
            ],
          ),
          CertificateFactsCard(certificate: certificate, today: today),
          CertificateFileSection(
            detail: detail,
            pdfViews: pdfViews,
            onOpen: onOpenFile,
            onShare: onShare,
            onUnreadable: onUnreadable,
          ),
          if (link != null)
            LabelledSection(
              label: l10n.fieldLink,
              child: CertificateLinkRow(link: link, onOpen: onOpenLink),
            ),
          if (description != null)
            LabelledSection(
              label: l10n.fieldDescription,
              child: Text(description, style: context.typography.body),
            ),
        ],
      ),
    );
  }
}
