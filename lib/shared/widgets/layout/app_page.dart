import 'package:flutter/material.dart';

import '../../../utils/style/app_dimensions.dart';
import '../../../utils/style/app_layout.dart';
import '../cancel_keyboard_gesture.dart';

/// The standard screen layout: a scrolling column of sections with the page
/// gutter, kept at a readable width on large screens.
class AppPage extends StatelessWidget {
  const AppPage({
    super.key,
    required this.children,
    this.appBar,
    this.bottomBar,
    this.floatingActionButton,
    this.sectionSpacing = AppSpacing.s24,
  });

  final List<Widget> children;
  final PreferredSizeWidget? appBar;
  final Widget? bottomBar;
  final Widget? floatingActionButton;
  final double sectionSpacing;

  @override
  Widget build(BuildContext context) {
    final gutter = AppLayout.gutterFor(MediaQuery.sizeOf(context).width);

    return Scaffold(
      appBar: appBar,
      bottomNavigationBar: bottomBar,
      floatingActionButton: floatingActionButton,
      body: CancelKeyboardGesture(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: gutter,
            vertical: AppSpacing.s24,
          ),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppLayout.maxContentWidth,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: sectionSpacing,
                children: children,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
