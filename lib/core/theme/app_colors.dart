import 'package:flutter/material.dart';

/// Smart Planet color tokens.
///
/// 1:1 translation of the Tailwind theme shipped in the Stitch export
/// (DESIGN.md - Soft Modernism, botanical green family). Every welcome-screen
/// widget reads from here so Flutter and the Figma/Stitch designs stay in lockstep.
abstract final class SpColors {
  // -- Primary (brand green) -------------------------------------------
  static const Color primary = Color(0xFF0F5238);
  static const Color primaryContainer = Color(0xFF2D6A4F);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryFixed = Color(0xFFB1F0CE);
  static const Color onPrimaryFixedVariant = Color(0xFF0E5138);

  // -- Secondary -------------------------------------------------------
  static const Color secondary = Color(0xFF3F6653);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color secondaryContainer = Color(0xFFBEEAD1);
  static const Color onSecondaryContainer = Color(0xFF436B58);

  // -- Tertiary --------------------------------------------------------
  static const Color tertiaryFixed = Color(0xFFCEE9D3);

  // -- Derived (pre-baked alpha so `const` widgets can use them) -------
  /// secondaryContainer @ 70% - IoT Sync badge icon circle.
  static const Color badgeSensorBg = Color(0xB2BEEAD1);

  // -- Surfaces --------------------------------------------------------
  static const Color surface = Color(0xFFE9FFED);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFE1FAE7);
  static const Color surfaceContainer = Color(0xFFDCF4E1);
  static const Color surfaceContainerHigh = Color(0xFFD6EEDC);
  static const Color surfaceVariant = Color(0xFFD0E8D6);

  // -- Content ---------------------------------------------------------
  static const Color onSurface = Color(0xFF0B1F14);
  static const Color onSurfaceVariant = Color(0xFF404943);
  static const Color outline = Color(0xFF707973);
  static const Color outlineVariant = Color(0xFFBFC9C1);

  // -- Shadows used by the welcome screen ------------------------------
  /// rgba(15, 82, 56, 0.12) - showcase card elevation.
  static const Color cardShadow = Color(0x1F0F5238);

  /// rgba(15, 82, 56, 0.35) - primary CTA glow.
  static const Color ctaShadow = Color(0x590F5238);

  /// rgba(0, 0, 0, 0.04) - fixed header hairline shadow.
  static const Color headerShadow = Color(0x0A000000);
}
