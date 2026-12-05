import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/widgets/app_icon.dart';
import '../../../../utils/assets/app_assets_icons.dart';
import '../../../../utils/style/app_dimensions.dart';
import '../../../../utils/style/app_motion.dart';
import '../../../../utils/style/theme/button_themes.dart';
import '../../../../utils/style/theme_context.dart';

/// Swiping [child] toward the start side reveals a Delete button. Swiping alone
/// deletes nothing, and touching anywhere else closes it, so only one is open.
/// Screen readers get the same action on the child.
class SwipeToDelete extends StatefulWidget {
  const SwipeToDelete({super.key, required this.onDelete, required this.child});

  final VoidCallback onDelete;
  final Widget child;

  @override
  State<SwipeToDelete> createState() => _SwipeToDeleteState();
}

class _SwipeToDeleteState extends State<SwipeToDelete>
    with SingleTickerProviderStateMixin {
  static const _revealedShare = AppSizes.swipeActionWidth + AppSpacing.s8;

  /// How far open: 0 is closed, 1 shows the whole button.
  late final _open = AnimationController(vsync: this, duration: AppMotion.base);

  @override
  void dispose() {
    _open.dispose();
    super.dispose();
  }

  bool get _isRightToLeft => Directionality.of(context) == TextDirection.rtl;

  void _drag(DragUpdateDetails details) {
    final towardStart = _isRightToLeft
        ? details.primaryDelta!
        : -details.primaryDelta!;
    _open.value += towardStart / _revealedShare;
  }

  /// A flick decides by its direction, a slow drag by how far it went.
  void _settle(DragEndDetails details) {
    final velocity = details.primaryVelocity!;
    final towardStart = _isRightToLeft ? velocity : -velocity;
    final isOpening = towardStart == 0 ? _open.value > 0.5 : towardStart > 0;
    isOpening ? _open.forward() : _open.reverse();
  }

  void _delete() {
    _open.reverse();
    widget.onDelete();
  }

  @override
  Widget build(BuildContext context) {
    final label = AppLocalizations.of(context).swipeDelete;
    return TapRegion(
      onTapOutside: (_) => _open.reverse(),
      child: GestureDetector(
        onHorizontalDragUpdate: _drag,
        onHorizontalDragEnd: _settle,
        child: AnimatedBuilder(
          animation: _open,
          builder: (context, child) => Stack(
            children: [
              if (!_open.isDismissed)
                PositionedDirectional(
                  top: 0,
                  bottom: 0,
                  end: 0,
                  width: AppSizes.swipeActionWidth,
                  child: _DeleteButton(label: label, onPressed: _delete),
                ),
              Transform.translate(
                key: const ValueKey('swipe-content'),
                offset: Offset(
                  (_isRightToLeft ? 1 : -1) * _open.value * _revealedShare,
                  0,
                ),
                // An open row only closes when touched.
                child: GestureDetector(
                  onTap: _open.isDismissed ? null : _open.reverse,
                  child: AbsorbPointer(
                    absorbing: !_open.isDismissed,
                    child: child,
                  ),
                ),
              ),
            ],
          ),
          child: MergeSemantics(
            child: Semantics(
              customSemanticsActions: {
                CustomSemanticsAction(label: label): widget.onDelete,
              },
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}

class _DeleteButton extends StatelessWidget {
  const _DeleteButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      style: AppButtonStyles.destructive(context.colors, context.typography)
          .copyWith(
            padding: const WidgetStatePropertyAll(
              EdgeInsets.all(AppSpacing.s4),
            ),
          ),
      onPressed: onPressed,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.s4,
          children: [const AppIcon(AppAssetsIcons.trash2), Text(label)],
        ),
      ),
    );
  }
}
