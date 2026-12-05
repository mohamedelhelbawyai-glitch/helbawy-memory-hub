import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../utils/assets/app_assets_icons.dart';
import '../../utils/style/app_dimensions.dart';

/// Renders an SVG icon from the assets, sized and colored like a Material icon.
///
/// Pass a path from `AppAssetsIcons`. When [size] or [color] is null, the icon
/// uses the ambient [IconTheme], so it fits buttons and follows both themes.
/// Directional icons flip in right-to-left layouts.
class AppIcon extends StatelessWidget {
  const AppIcon(
    this.assetPath, {
    super.key,
    this.size,
    this.color,
    this.semanticLabel,
  });

  final String assetPath;
  final double? size;
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final iconTheme = IconTheme.of(context);
    final effectiveSize = size ?? iconTheme.size ?? AppSizes.icon;
    final effectiveColor = color ?? iconTheme.color;

    return SvgPicture.asset(
      assetPath,
      width: effectiveSize,
      height: effectiveSize,
      matchTextDirection: AppAssetsIcons.mirroredInRtl.contains(assetPath),
      semanticsLabel: semanticLabel,
      excludeFromSemantics: semanticLabel == null,
      colorFilter: effectiveColor == null
          ? null
          : ColorFilter.mode(effectiveColor, BlendMode.srcIn),
    );
  }
}
