import 'package:flutter/material.dart';

/// Colors for the cozy fantasy redesign, sampled from
/// everstride-docs/image/ux-board.png and adjusted for text contrast.
@immutable
class CozyColors extends ThemeExtension<CozyColors> {
  const CozyColors({
    required this.surface,
    required this.panel,
    required this.panelBorder,
    required this.ink,
    required this.inkMuted,
    required this.track,
    required this.danger,
    required this.dangerPanel,
  });

  static const light = CozyColors(
    surface: Color(0xFFF8E9DF),
    panel: Color(0xFFFBEFE5),
    panelBorder: Color(0xFFFFFAF5),
    ink: Color(0xFF4A1C5C),
    inkMuted: Color(0xFF6B4A78),
    track: Color(0xFFE0CCC3),
    danger: Color(0xFFB3261E),
    dangerPanel: Color(0xFFFCE1DB),
  );

  static const dark = CozyColors(
    surface: Color(0xFF2A1B36),
    panel: Color(0xFF3A2849),
    panelBorder: Color(0xFF54406A),
    ink: Color(0xFFF6EAF8),
    inkMuted: Color(0xFFC9B3D1),
    track: Color(0xFF54406A),
    danger: Color(0xFFFF9A92),
    dangerPanel: Color(0xFF4A2530),
  );

  // The same in both modes.
  static const primaryTop = Color(0xFF9460AC);
  static const primaryBottom = Color(0xFF7F4B98);
  static const onPrimary = Color(0xFFFFFFFF);
  static const gold = Color(0xFFF4D6A9);
  static const onGold = Color(0xFF4A1C5C);

  static const primaryGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [primaryTop, primaryBottom],
  );

  final Color surface;
  final Color panel;
  final Color panelBorder;
  final Color ink;
  final Color inkMuted;
  final Color track;
  final Color danger;
  final Color dangerPanel;

  static CozyColors of(BuildContext context) =>
      Theme.of(context).extension<CozyColors>() ?? light;

  @override
  CozyColors copyWith({
    Color? surface,
    Color? panel,
    Color? panelBorder,
    Color? ink,
    Color? inkMuted,
    Color? track,
    Color? danger,
    Color? dangerPanel,
  }) => CozyColors(
    surface: surface ?? this.surface,
    panel: panel ?? this.panel,
    panelBorder: panelBorder ?? this.panelBorder,
    ink: ink ?? this.ink,
    inkMuted: inkMuted ?? this.inkMuted,
    track: track ?? this.track,
    danger: danger ?? this.danger,
    dangerPanel: dangerPanel ?? this.dangerPanel,
  );

  @override
  CozyColors lerp(CozyColors? other, double t) {
    if (other == null) return this;
    return CozyColors(
      surface: Color.lerp(surface, other.surface, t)!,
      panel: Color.lerp(panel, other.panel, t)!,
      panelBorder: Color.lerp(panelBorder, other.panelBorder, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      inkMuted: Color.lerp(inkMuted, other.inkMuted, t)!,
      track: Color.lerp(track, other.track, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerPanel: Color.lerp(dangerPanel, other.dangerPanel, t)!,
    );
  }
}
