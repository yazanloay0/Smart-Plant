import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// Assembles the global [ThemeData] for Smart Planet.
///
/// Widgets still use [SpColors] / [SpTypography] directly for pixel-accurate
/// Stitch parity; the theme provides the baseline (font family, color scheme,
/// scaffold background, ink effects) for everything Material-owned.
ThemeData buildSpTheme() {
  const scheme = ColorScheme.light(
    primary: SpColors.primary,
    onPrimary: SpColors.onPrimary,
    primaryContainer: SpColors.primaryContainer,
    secondary: SpColors.secondary,
    onSecondary: SpColors.onSecondary,
    secondaryContainer: SpColors.secondaryContainer,
    onSecondaryContainer: SpColors.onSecondaryContainer,
    surface: SpColors.surface,
    onSurface: SpColors.onSurface,
    onSurfaceVariant: SpColors.onSurfaceVariant,
    outline: SpColors.outline,
    outlineVariant: SpColors.outlineVariant,
    surfaceContainerHighest: SpColors.surfaceVariant,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: SpColors.surface,
    fontFamily: GoogleFonts.plusJakartaSans().fontFamily,
    splashFactory: InkSparkle.splashFactory,
  );
}
