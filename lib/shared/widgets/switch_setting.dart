import 'package:flutter/material.dart';

import '../../utils/style/theme_context.dart';

/// A titled switch with its explanation.
class SwitchSetting extends StatelessWidget {
  const SwitchSetting({
    super.key,
    required this.title,
    required this.description,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String description;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title, style: context.typography.button),
      subtitle: Text(
        description,
        style: context.typography.bodySmall.copyWith(
          color: context.colors.mutedForeground,
        ),
      ),
      value: value,
      onChanged: onChanged,
    );
  }
}
