import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/utils/date_format.dart';
import '../../../../shared/widgets/app_badge.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/labelled_section.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/theme_context.dart';
import '../../domain/entities/certificate.dart';
import '../../domain/entities/certificate_status.dart';
import 'certificate_status_badge.dart';

/// Issuer, dates and credential ID.
class CertificateFactsCard extends StatelessWidget {
  const CertificateFactsCard({
    super.key,
    required this.certificate,
    required this.today,
  });

  final Certificate certificate;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final expires = certificate.expiryDate;
    final credentialId = certificate.credentialId;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s12,
        children: [
          _Fact(label: l10n.fieldIssuer, value: certificate.issuer),
          const Divider(),
          _Fact(
            label: l10n.fieldIssueDate,
            value: formatShortDate(context, certificate.issueDate),
          ),
          const Divider(),
          _Fact(
            label: l10n.fieldExpiryDate,
            value: expires == null
                ? l10n.expiryNone
                : formatShortDate(context, expires),
            note: expires == null
                ? null
                : _ExpiryNote(expiryDate: expires, today: today),
          ),
          if (credentialId != null) ...[
            const Divider(),
            _Fact(
              label: l10n.fieldCredentialId,
              value: credentialId,
              direction: TextDirection.ltr,
            ),
          ],
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({
    required this.label,
    required this.value,
    this.note,
    this.direction,
  });

  final String label;
  final String value;
  final Widget? note;
  final TextDirection? direction;

  @override
  Widget build(BuildContext context) {
    final note = this.note;
    return LabelledSection(
      label: label,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.s4,
        children: [
          Text(value, textDirection: direction, style: context.typography.body),
          ?note,
        ],
      ),
    );
  }
}

class _ExpiryNote extends StatelessWidget {
  const _ExpiryNote({required this.expiryDate, required this.today});

  final DateTime expiryDate;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final days = CertificateStatus.daysBetween(today, expiryDate);
    final text = switch (days) {
      0 => l10n.expiryToday,
      > 0 => l10n.expiresInDays(days),
      _ => l10n.expiredDaysAgo(-days),
    };
    return AppBadge(
      text,
      variant: CertificateStatus.of(expiryDate, today: today).badgeVariant,
    );
  }
}
