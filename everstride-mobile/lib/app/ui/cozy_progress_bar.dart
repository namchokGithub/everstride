import 'package:flutter/material.dart';

import '../theme/cozy_colors.dart';

/// Rounded bar. Values outside 0 to 1 are clamped.
class CozyProgressBar extends StatelessWidget {
  const CozyProgressBar({
    super.key,
    required this.value,
    required this.semanticLabel,
    this.height = 12,
  });

  final double value;
  final String semanticLabel;
  final double height;

  @override
  Widget build(BuildContext context) {
    final colors = CozyColors.of(context);
    final fraction = value.clamp(0.0, 1.0);
    final radius = BorderRadius.circular(height / 2);
    return Semantics(
      label: semanticLabel,
      value: '${(fraction * 100).round()}%',
      child: Container(
        height: height,
        alignment: AlignmentDirectional.centerStart,
        decoration: BoxDecoration(
          color: colors.track,
          borderRadius: radius,
          border: Border.all(color: colors.panelBorder, width: 1.5),
        ),
        child: FractionallySizedBox(
          widthFactor: fraction,
          heightFactor: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: CozyColors.primaryGradient,
              borderRadius: radius,
            ),
          ),
        ),
      ),
    );
  }
}
