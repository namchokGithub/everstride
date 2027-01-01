import 'package:flutter/material.dart';

import '../theme/cozy_colors.dart';

/// The cream card behind most content. It is slightly translucent instead of
/// blurred, because a live blur over a full-screen picture costs frame time.
class CozyPanel extends StatelessWidget {
  const CozyPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 24,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;

  static BoxDecoration decoration(CozyColors colors, {double radius = 24}) =>
      BoxDecoration(
        color: colors.panel.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: colors.panelBorder, width: 1.5),
        boxShadow: shadow,
      );

  static const shadow = [
    BoxShadow(color: Color(0x264A1C5C), blurRadius: 12, offset: Offset(0, 4)),
  ];

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: decoration(CozyColors.of(context), radius: radius),
    child: Padding(padding: padding, child: child),
  );
}
