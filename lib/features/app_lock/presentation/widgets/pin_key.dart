import 'package:flutter/material.dart';

import '../../../../utils/style/app_dimensions.dart';

class PinKeyRow extends StatelessWidget {
  const PinKeyRow({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: AppSpacing.s12,
      children: [
        for (final child in children)
          Expanded(
            child: SizedBox(height: AppSizes.pinKeyHeight, child: child),
          ),
      ],
    );
  }
}

class PinKey extends StatelessWidget {
  PinKey.digit(int digit, {Key? key, required VoidCallback? onPressed})
    : this._(
        key: key ?? ValueKey('pin-key-$digit'),
        onPressed: onPressed,
        isOutlined: true,
        child: FittedBox(child: Text('$digit')),
      );

  const PinKey.action({
    Key? key,
    required String label,
    required VoidCallback? onPressed,
    required Widget child,
  }) : this._(
         key: key,
         label: label,
         onPressed: onPressed,
         isOutlined: false,
         child: child,
       );

  const PinKey._({
    super.key,
    required this.child,
    required this.onPressed,
    required this.isOutlined,
    this.label,
  });

  final Widget child;
  final VoidCallback? onPressed;
  final bool isOutlined;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final button = isOutlined
        ? OutlinedButton(onPressed: onPressed, child: child)
        : TextButton(onPressed: onPressed, child: child);
    return label == null ? button : Semantics(label: label, child: button);
  }
}
