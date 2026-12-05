import 'package:flutter/material.dart';

import '../../../../shared/widgets/app_icon.dart';
import '../../../../utils/assets/app_assets_icons.dart';
import '../../../../utils/style/theme_context.dart';

/// Stands where a file is still being drawn.
class FilePlaceholder extends StatelessWidget {
  const FilePlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: AppIcon(
        AppAssetsIcons.file,
        color: context.colors.mutedForeground,
      ),
    );
  }
}
