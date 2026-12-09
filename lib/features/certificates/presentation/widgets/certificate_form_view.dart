import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/result.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/layout/app_page.dart';
import '../../../../shared/widgets/storage_full_banner.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/app_motion.dart';
import '../../domain/usecases/validate_certificate.dart';
import '../bloc/certificate_form_bloc.dart';
import 'certificate_form_fields.dart';

/// The form being edited, with its banner and actions.
class CertificateFormView extends StatefulWidget {
  const CertificateFormView({
    super.key,
    required this.state,
    required this.today,
    this.certificateId,
  });

  final CertificateFormEditingState state;
  final DateTime today;

  /// The certificate being edited; null for a new one.
  final int? certificateId;

  @override
  State<CertificateFormView> createState() => _CertificateFormViewState();
}

class _CertificateFormViewState extends State<CertificateFormView> {
  final _fieldKeys = {
    for (final error in CertificateError.values) error: GlobalKey(),
  };

  @override
  void didUpdateWidget(CertificateFormView old) {
    super.didUpdateWidget(old);
    if (widget.state.rejectedSaveCount > old.state.rejectedSaveCount) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _showFirstError());
    }
  }

  /// The errors are declared in the order of their fields.
  void _showFirstError() {
    if (!mounted) return;
    for (final error in CertificateError.values) {
      final field = _fieldKeys[error]!.currentContext;
      if (widget.state.errors.contains(error) && field != null) {
        Scrollable.ensureVisible(field, duration: AppMotion.base);
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = widget.state;
    void save() => context.read<CertificateFormBloc>().add(
      const CertificateFormSaveRequestedEvent(),
    );
    final (title, saveLabel) = widget.certificateId == null
        ? (l10n.certNewTitle, l10n.save)
        : (l10n.certEditTitle, l10n.saveChanges);
    return AppPage(
      appBar: AppBar(title: Text(title)),
      children: [
        if (state.saveFailure == FailureKind.storageFull)
          StorageFullBanner(onRetry: save),
        CertificateFormFields(
          // Keeps its place when the banner appears above it.
          key: const ValueKey('certificate-form-fields'),
          state: state,
          today: widget.today,
          fieldKeys: _fieldKeys,
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.s8,
          children: [
            FilledButton(
              onPressed: state.isBusy ? null : save,
              child: Text(saveLabel),
            ),
            OutlinedButton(
              onPressed: state.isSaving
                  ? null
                  : () => Navigator.of(context).maybePop(),
              child: Text(l10n.cancel),
            ),
          ],
        ),
      ],
    );
  }
}
