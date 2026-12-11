import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../navigation/app_routes.dart';
import '../../../../shared/certificate_lookup/domain/entities/certificate_reference.dart';
import '../../../../shared/utils/typed_text_direction.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../../../utils/assets/app_assets_icons.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/theme_context.dart';

/// A certificate linked to the skill. Opens on top, so Back returns here.
class LinkedCertificateTile extends StatelessWidget {
  const LinkedCertificateTile(this.certificate, {super.key});

  final CertificateReference certificate;

  @override
  Widget build(BuildContext context) {
    final issuer = certificate.issuer;
    return AppCard(
      onTap: () => context.push(AppRoutes.certificate(certificate.id)),
      child: Row(
        spacing: AppSpacing.s12,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.s4,
              children: [
                Text(
                  certificate.title,
                  textDirection: typedTextDirection(certificate.title),
                  style: context.typography.body,
                ),
                if (issuer.isNotEmpty)
                  Text(
                    issuer,
                    textDirection: typedTextDirection(issuer),
                    style: context.typography.caption.copyWith(
                      color: context.colors.mutedForeground,
                    ),
                  ),
              ],
            ),
          ),
          const AppIcon(AppAssetsIcons.chevronRight),
        ],
      ),
    );
  }
}
