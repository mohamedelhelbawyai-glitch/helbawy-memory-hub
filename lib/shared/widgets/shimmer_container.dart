import 'package:flutter/material.dart';
import 'package:shimmer_animation/shimmer_animation.dart';

import '../../utils/style/app_dimensions.dart';
import '../../utils/style/theme_context.dart';

/// A shimmering placeholder box for loading content.
class ShimmerContainer extends StatelessWidget {
  const ShimmerContainer({
    super.key,
    this.height = 200,
    this.width = 200,
    this.color,
    this.borderRadius = AppRadius.small,
  });

  final double height, width, borderRadius;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Shimmer(
      child: Container(
        height: height,
        width: width,
        decoration: BoxDecoration(
          color: color ?? context.colors.cardHover,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ),
    );
  }
}
