import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../shared/widgets/app_empty_state.dart';
import '../../shared/widgets/layout/app_page.dart';
import '../../utils/assets/app_assets_icons.dart';
import '../app_routes.dart';

/// Shown when the requested URL does not match any route.
class NotFoundPage extends StatelessWidget {
  const NotFoundPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppPage(
      children: [
        AppEmptyState(
          iconPath: AppAssetsIcons.fileQuestion,
          title: l10n.pageNotFound,
          action: TextButton(
            onPressed: () => context.go(AppRoutes.home),
            child: Text(l10n.goHome),
          ),
        ),
      ],
    );
  }
}
