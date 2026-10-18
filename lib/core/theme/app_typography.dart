import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Smart Planet type scale — Plus Jakarta Sans, straight from the Stitch
/// `tailwind.config` fontSize tokens. `letterSpacing` values are the em
/// values from the design converted to logical pixels at each size.
abstract final class SpTypography {
  static TextStyle _base(double size, double lineHeight, FontWeight weight, double letterSpacing) {
    return GoogleFonts.plusJakartaSans(
      fontSize: size,
      height: lineHeight / size,
      fontWeight: weight,
      letterSpacing: letterSpacing,
    );
  }

  /// 36/44, -0.03em, 800
  static final TextStyle displayLg = _base(36, 44, FontWeight.w800, -1.08);

  /// 30/38, -0.02em, 700
  static final TextStyle headlineLg = _base(30, 38, FontWeight.w700, -0.60);

  /// 26/34, -0.02em, 800 — used by the welcome headline.
  static final TextStyle headlineLgMobile = _base(26, 34, FontWeight.w800, -0.52);

  /// 22/30, -0.01em, 600
  static final TextStyle headlineMd = _base(22, 30, FontWeight.w600, -0.22);

  /// 18/24, 600 — screen titles ("Authentication").
  static final TextStyle titleMd = _base(18, 24, FontWeight.w600, 0);

  /// 16/26, 400
  static final TextStyle bodyLg = _base(16, 26, FontWeight.w400, 0);

  /// 14/22, 400 — default body copy.
  static final TextStyle bodyMd = _base(14, 22, FontWeight.w400, 0);

  /// 14/20, +0.01em, 600 — buttons and inline links.
  static final TextStyle labelLg = _base(14, 20, FontWeight.w600, 0.14);

  /// 12/16, +0.02em, 600 — chips and badge titles.
  static final TextStyle labelMd = _base(12, 16, FontWeight.w600, 0.24);

  /// 11/14, +0.03em, 500 — micro labels and telemetry captions.
  static final TextStyle labelSm = _base(11, 14, FontWeight.w500, 0.33);
}
