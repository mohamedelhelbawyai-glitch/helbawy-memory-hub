import 'package:flutter/material.dart';

import '../../utils/style/app_dimensions.dart';
import '../../utils/style/theme_context.dart';

/// A terminal style page heading, such as `$ ls ~/memory`, with a plain
/// subtitle.
///
/// Left-to-right layouts show the command as the heading. Right-to-left layouts
/// show the localized [title] as the heading with the command above it.
class CommandHeader extends StatelessWidget {
  const CommandHeader({
    super.key,
    required this.command,
    required this.title,
    required this.subtitle,
  });

  /// A shell command; it is not translated.
  final String command;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final isRightToLeft = Directionality.of(context) == TextDirection.rtl;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.s8,
      children: [
        if (isRightToLeft) ...[
          _Command(command, style: context.typography.caption),
          Semantics(
            header: true,
            child: Text(title, style: context.typography.h3),
          ),
        ] else
          Semantics(
            header: true,
            label: title,
            excludeSemantics: true,
            child: _Command(
              command,
              style: context.typography.code.copyWith(
                fontSize: 24,
                height: 1.3,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        Text(
          subtitle,
          style: context.typography.bodySmall.copyWith(
            color: context.colors.mutedForeground,
          ),
        ),
      ],
    );
  }
}

class _Command extends StatelessWidget {
  const _Command(this.command, {required this.style});

  final String command;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: r'$ ',
            style: TextStyle(color: context.colors.mutedForeground),
          ),
          TextSpan(text: command),
        ],
      ),
      style: style,
      textDirection: TextDirection.ltr,
    );
  }
}
