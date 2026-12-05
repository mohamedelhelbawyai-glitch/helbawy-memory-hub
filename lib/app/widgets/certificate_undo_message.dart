import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../utils/style/app_dimensions.dart';
import '../../utils/style/app_motion.dart';
import '../../utils/style/theme_context.dart';

/// The content of the Undo snack bar, above a line that runs out with the time
/// left.
class CertificateUndoMessage extends StatefulWidget {
  const CertificateUndoMessage({
    super.key,
    required this.hasUndoFailed,
    required this.remaining,
    required this.onShown,
    required this.onUndo,
  });

  final bool hasUndoFailed;
  final Duration Function() remaining;

  /// Called after the first frame it is on screen.
  final VoidCallback onShown;
  final VoidCallback onUndo;

  @override
  State<CertificateUndoMessage> createState() => _CertificateUndoMessageState();
}

class _CertificateUndoMessageState extends State<CertificateUndoMessage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _line;

  @override
  void initState() {
    super.initState();
    final left = widget.remaining();
    final time = left.isNegative ? Duration.zero : left;
    // The line tells the time, so reduced motion must not hurry it.
    _line = AnimationController(
      vsync: this,
      value: time.inMicroseconds / AppMotion.undo.inMicroseconds,
      animationBehavior: AnimationBehavior.preserve,
    )..animateTo(0, duration: time);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onShown();
    });
  }

  @override
  void dispose() {
    _line.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.s16,
            AppSpacing.s4,
            AppSpacing.s4,
            AppSpacing.s4,
          ),
          child: Row(
            spacing: AppSpacing.s8,
            children: [
              Expanded(
                child: Text(
                  widget.hasUndoFailed
                      ? l10n.couldNotSave
                      : l10n.deletedMessage,
                ),
              ),
              TextButton(onPressed: widget.onUndo, child: Text(l10n.undo)),
            ],
          ),
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: AnimatedBuilder(
            animation: _line,
            builder: (context, _) => FractionallySizedBox(
              widthFactor: _line.value,
              child: ColoredBox(
                key: const ValueKey('undo-line'),
                color: context.colors.foreground,
                child: const SizedBox(height: AppSizes.undoLineHeight),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
