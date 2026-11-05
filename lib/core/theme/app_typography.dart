import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

abstract final class SpTypography {
  static TextStyle _base(
    double size,
    double lineHeight,
    FontWeight weight,
    double letterSpacing,
  ) {
    return GoogleFonts.manrope(
      fontSize: size,
      height: lineHeight / size,
      fontWeight: weight,
      letterSpacing: letterSpacing,
    );
  }

  static final TextStyle displayLg = _base(36, 44, FontWeight.w800, -1.08);
  static final TextStyle headlineLg = _base(30, 38, FontWeight.w700, -0.60);
  static final TextStyle headlineLgMobile =
      _base(26, 34, FontWeight.w800, -0.52);
  static final TextStyle headlineMd = _base(22, 30, FontWeight.w600, -0.22);
  static final TextStyle titleMd = _base(18, 24, FontWeight.w600, 0);
  static final TextStyle bodyLg = _base(16, 26, FontWeight.w400, 0);
  static final TextStyle bodyMd = _base(14, 22, FontWeight.w400, 0);
  static final TextStyle labelLg = _base(14, 20, FontWeight.w600, 0.14);
  static final TextStyle labelMd = _base(12, 16, FontWeight.w600, 0.24);
  static final TextStyle labelSm = _base(11, 14, FontWeight.w500, 0.33);
}
