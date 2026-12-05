import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../navigation/app_routes.dart';

class AddCertificateButton extends StatelessWidget {
  const AddCertificateButton({super.key});

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: () => context.go(AppRoutes.certificateNew),
      child: Text(AppLocalizations.of(context).certAdd),
    );
  }
}
