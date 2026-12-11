import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/certificate_lookup/domain/entities/certificate_reference.dart';
import '../../../../shared/widgets/labelled_section.dart';
import '../../../../utils/style/app_dimensions.dart';
import 'linked_certificate_tile.dart';
import 'name_order_of.dart';

/// The certificates linked to the skill, by title A to Z.
class SkillLinkedCertificatesSection extends StatelessWidget {
  const SkillLinkedCertificatesSection(this.certificates, {super.key});

  final List<CertificateReference> certificates;

  @override
  Widget build(BuildContext context) {
    final order = nameOrderOf(context);
    final sorted = [...certificates]
      ..sort((a, b) => order.compare(a.title, b.title));
    return LabelledSection(
      label: AppLocalizations.of(context).skillLinkedCertificates,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s8,
        children: [
          for (final certificate in sorted)
            LinkedCertificateTile(certificate, key: ValueKey(certificate.id)),
        ],
      ),
    );
  }
}
