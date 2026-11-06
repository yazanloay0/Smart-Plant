import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

class OnboardingStepper extends StatelessWidget {
  const OnboardingStepper({
    super.key,
    required this.page,
    required this.count,
    this.onDotTap,
    this.activeColor = SpColors.primary,
    this.inactiveColor,
    this.gap = 8,
  });

  final int page;
  final int count;
  final ValueChanged<int>? onDotTap;
  final Color activeColor;
  final Color? inactiveColor;
  final double gap;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(count, (index) {
        final active = index == page;
        return GestureDetector(
          onTap: onDotTap == null ? null : () => onDotTap!(index),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
            width: active ? 28 : 8,
            height: 8,
            margin: EdgeInsets.only(right: index == count - 1 ? 0 : gap),
            decoration: BoxDecoration(
              color: active
                  ? activeColor
                  : (inactiveColor ??
                      SpColors.outlineVariant.withValues(alpha: 0.60)),
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        );
      }),
    );
  }
}
