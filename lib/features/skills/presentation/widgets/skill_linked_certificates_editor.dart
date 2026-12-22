import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/certificate_lookup/domain/entities/certificate_reference.dart';
import '../../../../shared/utils/typed_text_direction.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../../../shared/widgets/form_field_label.dart';
import '../../../../utils/assets/app_assets_icons.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/theme_context.dart';
import '../../domain/entities/skill_draft.dart';
import '../bloc/skill_form_bloc.dart';
import 'certificate_picker_sheet.dart';
import 'name_order_of.dart';

/// The certificates linked in the form, A to Z, with a way to pick more.
class SkillLinkedCertificatesEditor extends StatelessWidget {
  const SkillLinkedCertificatesEditor({super.key, required this.draft});

  final SkillDraft draft;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final order = nameOrderOf(context);
    final linked = [...draft.linkedCertificates]
      ..sort((a, b) => order.compare(a.title, b.title));
    return FormFieldLabel(
      label: l10n.skillLinkedCertificates,
      isOptional: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s8,
        children: [
          for (final certificate in linked)
            _LinkedCertificateRow(
              key: ValueKey(certificate.id),
              certificate: certificate,
            ),
          OutlinedButton.icon(
            onPressed: () => _pick(context),
            icon: const AppIcon(AppAssetsIcons.link),
            label: Text(l10n.skillLinkCertificate),
          ),
        ],
      ),
    );
  }

  Future<void> _pick(BuildContext context) async {
    final bloc = context.read<SkillFormBloc>();
    final picked = await showCertificatePicker(
      context,
      linked: draft.linkedCertificateIds,
    );
    if (picked != null && !bloc.isClosed) {
      bloc.add(SkillFormCertificatesLinkedEvent(picked));
    }
  }
}

class _LinkedCertificateRow extends StatelessWidget {
  const _LinkedCertificateRow({super.key, required this.certificate});

  final CertificateReference certificate;

  @override
  Widget build(BuildContext context) {
    final issuer = certificate.issuer;
    return Row(
      spacing: AppSpacing.s8,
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
        IconButton(
          tooltip: AppLocalizations.of(context).skillRemoveLink,
          onPressed: () => context.read<SkillFormBloc>().add(
            SkillFormCertificateUnlinkedEvent(certificate.id),
          ),
          icon: const AppIcon(AppAssetsIcons.x),
        ),
      ],
    );
  }
}
