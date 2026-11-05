import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class SpBrandMark extends StatelessWidget {
  const SpBrandMark({super.key, this.size = 40, this.radius = 12});

  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [SpColors.primary, SpColors.primaryContainer],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(radius),
        boxShadow: const [
          BoxShadow(
            color: SpColors.softShadow,
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Icon(
        Icons.eco,
        size: size * 0.55,
        color: SpColors.onPrimary,
      ),
    );
  }
}
