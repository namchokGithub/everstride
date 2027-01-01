import 'package:flutter/material.dart';

import '../theme/cozy_colors.dart';
import '../theme/cozy_text.dart';
import 'cozy_panel.dart';

enum CozyButtonVariant { primary, secondary, danger }

/// Pill button, full width unless [compact]. A null [onPressed] disables it.
class CozyButton extends StatelessWidget {
  const CozyButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = CozyButtonVariant.primary,
    this.leading,
    this.showChevron = false,
    this.busy = false,
    double? minHeight,
    this.compact = false,
  }) : minHeight = minHeight ?? (compact ? 48 : 64);

  final String label;
  final VoidCallback? onPressed;
  final CozyButtonVariant variant;
  final Widget? leading;
  final bool showChevron;

  /// Shows a spinner in place of [leading] and ignores taps.
  final bool busy;
  final double minHeight;

  /// Only as wide as its label, for use inside a row.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = CozyColors.of(context);
    final (foreground, fill, border) = switch (variant) {
      CozyButtonVariant.primary => (
        CozyColors.onPrimary,
        null,
        const Color(0xFFC9A3DB),
      ),
      CozyButtonVariant.secondary => (
        colors.ink,
        colors.panel,
        colors.panelBorder,
      ),
      CozyButtonVariant.danger => (
        colors.danger,
        colors.dangerPanel,
        colors.panelBorder,
      ),
    };
    final onTap = busy ? null : onPressed;
    final radius = BorderRadius.circular(minHeight / 2);
    final textStyle = variant == CozyButtonVariant.primary && !compact
        ? CozyText.button
        : CozyText.section;
    final icon = busy
        ? SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(strokeWidth: 2, color: foreground),
          )
        : leading;

    return Semantics(
      button: true,
      enabled: onTap != null,
      child: Opacity(
        opacity: onPressed == null ? 0.5 : 1,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: CozyPanel.shadow,
          ),
          child: Material(
            type: MaterialType.transparency,
            child: Ink(
              decoration: BoxDecoration(
                color: fill,
                gradient: fill == null ? CozyColors.primaryGradient : null,
                borderRadius: radius,
                border: Border.all(color: border, width: 1.5),
              ),
              child: InkWell(
                onTap: onTap,
                borderRadius: radius,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: minHeight,
                    minWidth: compact ? 0 : double.infinity,
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: compact ? 16 : 20,
                      vertical: 8,
                    ),
                    child: Row(
                      mainAxisSize: compact
                          ? MainAxisSize.min
                          : MainAxisSize.max,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (icon != null) ...[icon, const SizedBox(width: 12)],
                        Flexible(
                          child: Text(
                            label,
                            textAlign: TextAlign.center,
                            style: textStyle.copyWith(color: foreground),
                          ),
                        ),
                        if (showChevron) ...[
                          const SizedBox(width: 4),
                          Icon(Icons.chevron_right, color: foreground),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Round icon button, for back and settings.
class CozyRoundButton extends StatelessWidget {
  const CozyRoundButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = CozyColors.of(context);
    return DecoratedBox(
      decoration: CozyPanel.decoration(colors),
      child: IconButton(
        constraints: const BoxConstraints.tightFor(width: 48, height: 48),
        padding: EdgeInsets.zero,
        tooltip: tooltip,
        color: colors.ink,
        onPressed: onPressed,
        icon: Icon(icon),
      ),
    );
  }
}
