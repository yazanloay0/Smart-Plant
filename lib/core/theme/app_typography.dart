import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// IBM Plex Sans Arabic covers Arabic and Latin, so both languages share one
/// typeface. No letter spacing: it breaks the joins between Arabic letters.
abstract final class SpTypography {
  static TextStyle _base(double size, double lineHeight, FontWeight weight) {
    return GoogleFonts.ibmPlexSansArabic(
      fontSize: size,
      height: lineHeight / size,
      fontWeight: weight,
    );
  }

  static final TextStyle displayLg = _base(34, 46, FontWeight.w700);
  static final TextStyle headlineLg = _base(28, 40, FontWeight.w700);
  static final TextStyle headlineLgMobile = _base(24, 36, FontWeight.w700);
  static final TextStyle headlineMd = _base(20, 30, FontWeight.w600);
  static final TextStyle titleMd = _base(17, 26, FontWeight.w600);
  static final TextStyle bodyLg = _base(16, 27, FontWeight.w400);
  static final TextStyle bodyMd = _base(14, 23, FontWeight.w400);
  static final TextStyle labelLg = _base(14, 21, FontWeight.w500);
  static final TextStyle labelMd = _base(12.5, 18, FontWeight.w500);
  static final TextStyle labelSm = _base(11.5, 16, FontWeight.w400);
}
