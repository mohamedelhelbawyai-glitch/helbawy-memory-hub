import 'package:flutter/material.dart';

import '../../shared/widgets/logo_mark.dart';
import '../../utils/style/app_dimensions.dart';

/// A blank screen in the theme's background, hiding the content behind it.
class PrivacyCover extends StatelessWidget {
  const PrivacyCover({super.key});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: const Center(child: LogoMark(size: AppSizes.logoLarge)),
    );
  }
}
