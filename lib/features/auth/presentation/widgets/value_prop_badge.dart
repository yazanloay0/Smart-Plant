import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';

/// One of the three "value proposition" micro-badges
/// (IoT Sync / Dr. Flora AI / Eco Delivery) on the welcome screen.
class ValuePropBadge extends StatelessWidget {
  const ValuePropBadge({
    super.key,
    required this.icon,
    required this.iconBackground,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final Color iconBackground;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    // p-3, rounded-2xl, bg-surface-container-lowest, shadow-sm
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: SpColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: SpColors.headerShadow,
            offset: Offset(0, 1),
            blurRadius: 3,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 36,
            height: 36,
            margin: const EdgeInsets.only(bottom: 6),
            decoration: BoxDecoration(
              color: iconBackground,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 20, color: SpColors.primary),
          ),
          Text(
            title,
            textAlign: TextAlign.center,
            style: SpTypography.labelMd.copyWith(color: SpColors.onSurface),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: SpTypography.labelSm.copyWith(color: SpColors.outline),
          ),
        ],
      ),
    );
  }
}
