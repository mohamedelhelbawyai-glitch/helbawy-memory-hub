import 'package:flutter/material.dart';

import '../../utils/assets/app_assets_images.dart';
import '../../utils/style/app_dimensions.dart';

/// The brand mark. Leave [semanticLabel] null when the app name sits next to it.
class LogoMark extends StatelessWidget {
  const LogoMark({
    super.key,
    this.size = AppSizes.logoSmall,
    this.semanticLabel,
  });

  final double size;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      AppAssetsImages.logoMark,
      width: size,
      height: size,
      filterQuality: FilterQuality.medium,
      semanticLabel: semanticLabel,
      excludeFromSemantics: semanticLabel == null,
    );
  }
}
