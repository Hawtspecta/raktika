import 'package:flutter/material.dart';

import '../theme.dart';

/// Responsive width breakpoints for phone vs tablet/laptop web layouts.
abstract final class AvvareBreakpoints {
  static const double desktop = 840;

  static bool isDesktop(BuildContext context) {
    return MediaQuery.sizeOf(context).width >= desktop;
  }
}

/// Centers content cleanly on laptop/desktop viewports while using full width
/// on phones.
class AvvarePageContainer extends StatelessWidget {
  const AvvarePageContainer({
    super.key,
    required this.child,
    this.maxWidth = 1040,
    this.padding = const EdgeInsets.all(AvvareSpacing.screenPadding),
  });

  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: padding,
          child: child,
        ),
      ),
    );
  }
}
