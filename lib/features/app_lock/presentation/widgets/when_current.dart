import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../shared/blocs/app_lock/app_lock_bloc.dart';

/// Runs [onDue] once, after [isDue] and only while the page is on top of an
/// app that is unlocked and in view.
///
/// A check or a save can finish while the app is away or the lock covers the
/// page. Acting then would skip the lock, or leave the lock instead of the page.
class WhenCurrent extends StatelessWidget {
  const WhenCurrent({
    super.key,
    required this.isDue,
    required this.onDue,
    required this.child,
  });

  final bool isDue;
  final VoidCallback onDue;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<AppLockBloc, AppLockState, bool>(
      selector: (state) =>
          state is AppLockLoadedState && (state.isLocked || state.isCovered),
      builder: (context, isHeldBack) =>
          _OnceOnTop(isDue: isDue && !isHeldBack, onDue: onDue, child: child),
    );
  }
}

class _OnceOnTop extends StatefulWidget {
  const _OnceOnTop({
    required this.isDue,
    required this.onDue,
    required this.child,
  });

  final bool isDue;
  final VoidCallback onDue;
  final Widget child;

  @override
  State<_OnceOnTop> createState() => _OnceOnTopState();
}

class _OnceOnTopState extends State<_OnceOnTop> {
  bool _hasRun = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _runIfDue();
  }

  @override
  void didUpdateWidget(_OnceOnTop oldWidget) {
    super.didUpdateWidget(oldWidget);
    _runIfDue();
  }

  void _runIfDue() {
    // Reading this subscribes to the route, so a later uncovering is seen.
    final isOnTop = ModalRoute.isCurrentOf(context) ?? false;
    if (!widget.isDue || !isOnTop || _hasRun) return;
    _hasRun = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onDue();
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
