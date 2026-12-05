import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/confirm_dialog.dart';
import '../bloc/certificate_deletion_cubit.dart';

/// Asks, then deletes. Completes with whether the certificate was deleted.
Future<bool> deleteAfterConfirming(
  BuildContext context,
  int certificateId,
) async {
  final l10n = AppLocalizations.of(context);
  final deletion = context.read<CertificateDeletionCubit>();
  final isConfirmed = await showDestructiveConfirm(
    context,
    title: l10n.deleteTitle,
    body: l10n.deleteBody,
    confirmLabel: l10n.deleteConfirm,
  );
  return isConfirmed && await deletion.delete(certificateId);
}
