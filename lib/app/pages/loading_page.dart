import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../shared/widgets/logo_mark.dart';
import '../../utils/style/app_dimensions.dart';

/// Shown while the stored settings are read.
class LoadingPage extends StatelessWidget {
  const LoadingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: LogoMark(
          size: AppSizes.logoLarge,
          semanticLabel: AppLocalizations.of(context).loading,
        ),
      ),
    );
  }
}
