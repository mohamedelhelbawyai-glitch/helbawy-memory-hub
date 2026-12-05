import 'package:flutter/material.dart';

import '../../../../core/clock.dart';

/// Rebuilds with the current date when its screen is shown again or the app
/// resumes, so statuses and day counts stay correct.
class TodayBuilder extends StatefulWidget {
  const TodayBuilder({super.key, required this.clock, required this.builder});

  final Clock clock;
  final Widget Function(BuildContext context, DateTime today) builder;

  @override
  State<TodayBuilder> createState() => _TodayBuilderState();
}

class _TodayBuilderState extends State<TodayBuilder> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: () => setState(() {}));
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Rebuilds when a route above this one comes or goes.
    ModalRoute.isCurrentOf(context);
    final now = widget.clock();
    return widget.builder(context, DateTime(now.year, now.month, now.day));
  }
}
