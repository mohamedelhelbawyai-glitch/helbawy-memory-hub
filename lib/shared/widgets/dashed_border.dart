import 'package:flutter/material.dart';

import '../../utils/style/app_dimensions.dart';

/// Draws a dashed rounded border around [child].
class DashedBorder extends StatelessWidget {
  const DashedBorder({super.key, required this.color, required this.child});

  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _DashedBorderPainter(color), child: child);
  }
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter(this.color);

  static const double _dash = AppSpacing.s4;
  static const double _gap = AppSpacing.s4;

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final outline = Path()
      ..addRRect(
        AppRadius.mediumAll.toRRect(
          (Offset.zero & size).deflate(AppSizes.borderWidth / 2),
        ),
      );
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = AppSizes.borderWidth;

    for (final metric in outline.computeMetrics()) {
      for (var start = 0.0; start < metric.length; start += _dash + _gap) {
        canvas.drawPath(metric.extractPath(start, start + _dash), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color;
}
