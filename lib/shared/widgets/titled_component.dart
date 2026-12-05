import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../utils/style/app_dimensions.dart';
import '../../utils/style/theme_context.dart';

/// A titled section with an optional "View All" action.
class TitledComponent extends StatelessWidget {
  const TitledComponent({
    super.key,
    required this.title,
    required this.child,
    this.showAll,
    this.titleStyle,
    this.titlePadding = EdgeInsets.zero,
    this.childPadding = EdgeInsets.zero,
  });

  final Widget child;
  final String title;
  final TextStyle? titleStyle;
  final EdgeInsetsGeometry titlePadding;
  final EdgeInsetsGeometry childPadding;
  final VoidCallback? showAll;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.s8,
      children: [
        Padding(
          padding: titlePadding,
          child: Row(
            spacing: AppSpacing.s12,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: titleStyle ?? context.typography.title,
                ),
              ),
              if (showAll != null)
                TextButton(
                  onPressed: showAll,
                  child: Text(AppLocalizations.of(context).viewAll),
                ),
            ],
          ),
        ),
        Padding(padding: childPadding, child: child),
      ],
    );
  }
}
