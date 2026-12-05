import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../navigation/app_routes.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../utils/assets/app_assets_icons.dart';

class CertificateGone extends StatelessWidget {
  const CertificateGone({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppEmptyState(
      iconPath: AppAssetsIcons.fileQuestion,
      title: l10n.goneTitle,
      description: l10n.goneBody,
      action: OutlinedButton(
        onPressed: () => context.go(AppRoutes.certificates),
        child: Text(l10n.backToList),
      ),
    );
  }
}
