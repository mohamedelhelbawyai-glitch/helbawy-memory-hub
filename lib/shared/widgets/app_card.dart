import 'package:flutter/material.dart';

import '../../utils/style/app_dimensions.dart';
import '../../utils/style/theme_context.dart';

/// The bordered surface of rows and fact blocks; tappable when [onTap] is set.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.borderColor,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final palette = context.colors;
    return Material(
      color: palette.card,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: borderColor ?? palette.border),
        borderRadius: AppRadius.mediumAll,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s12),
          child: child,
        ),
      ),
    );
  }
}
