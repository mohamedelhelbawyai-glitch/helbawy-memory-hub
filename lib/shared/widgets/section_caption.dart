import 'package:flutter/material.dart';

import '../../utils/style/theme_context.dart';

/// A small muted heading such as `// privacy`.
class SectionCaption extends StatelessWidget {
  const SectionCaption(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(
        text,
        style: context.typography.caption.copyWith(
          color: context.colors.mutedForeground,
        ),
      ),
    );
  }
}
