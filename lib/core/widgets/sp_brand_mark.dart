import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// The approved SmartPlanet logo, the same artwork used on the welcome,
/// sign-in and sign-up screens. The image already contains the app name,
/// so don't place an extra name label next to it.
class SpBrandMark extends StatelessWidget {
  const SpBrandMark({super.key, this.height = 38});

  static const String asset = 'assets/images/logo_smart_planet.png';

  final double height;

  @override
  Widget build(BuildContext context) {
    // The artwork is a fixed image: never mirror it in RTL.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Image.asset(
        asset,
        height: height,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) =>
            Icon(Icons.eco, size: height * 0.8, color: SpColors.primary),
      ),
    );
  }
}
