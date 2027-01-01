import 'package:flutter/material.dart';

import 'cozy_colors.dart';
import 'cozy_text.dart';

/// Material theme for the parts the cozy components don't draw, such as the
/// date picker, text fields, and snack bars.
abstract final class AppTheme {
  static final light = _build(Brightness.light, CozyColors.light);
  static final dark = _build(Brightness.dark, CozyColors.dark);

  static ThemeData _build(Brightness brightness, CozyColors colors) {
    final scheme = ColorScheme.fromSeed(
      seedColor: CozyColors.primaryTop,
      brightness: brightness,
      surface: colors.panel,
      onSurface: colors.ink,
      onSurfaceVariant: colors.inkMuted,
      error: colors.danger,
    );
    return ThemeData(
      useMaterial3: true,
      fontFamily: CozyText.family,
      extensions: [colors],
      colorScheme: scheme,
      scaffoldBackgroundColor: colors.surface,
      dialogTheme: DialogThemeData(
        backgroundColor: colors.panel,
        surfaceTintColor: Colors.transparent,
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.panel,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}
