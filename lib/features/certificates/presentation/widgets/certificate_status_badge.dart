import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_badge.dart';
import '../../domain/entities/certificate_status.dart';

extension CertificateStatusStyle on CertificateStatus {
  AppBadgeVariant get badgeVariant => switch (this) {
    CertificateStatus.active => AppBadgeVariant.success,
    CertificateStatus.expiringSoon => AppBadgeVariant.warning,
    CertificateStatus.expired => AppBadgeVariant.destructive,
  };
}

class CertificateStatusBadge extends StatelessWidget {
  const CertificateStatusBadge(this.status, {super.key});

  final CertificateStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppBadge(switch (status) {
      CertificateStatus.active => l10n.statusActive,
      CertificateStatus.expiringSoon => l10n.statusExpiring,
      CertificateStatus.expired => l10n.statusExpired,
    }, variant: status.badgeVariant);
  }
}
