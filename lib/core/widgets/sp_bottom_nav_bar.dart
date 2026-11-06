import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

class SpBottomNavBar extends StatelessWidget {
  const SpBottomNavBar({
    super.key,
    required this.selectedIndex,
    required this.onTap,
    this.labels,
  });

  final int selectedIndex;

  final ValueChanged<int> onTap;

  /// Optional localized labels, in destination order. Falls back to the
  /// English labels defined on [destinations].
  final List<String>? labels;

  static const double _totalHeight = 106;
  static const double _sheetTop = 20;
  static const double _sheetBottomGap = 10;
  static const double _sheetInset = 16;
  static const double _sheetRadius = 20;
  static const double _circleSize = 60;
  static const double _circleRing = 5;

  static const List<SpNavDestination> destinations = [
    SpNavDestination(icon: Icons.home_outlined, label: 'Home'),
    SpNavDestination(icon: Icons.shopping_bag_outlined, label: 'Store'),
    SpNavDestination(
      icon: Icons.document_scanner,
      label: 'AI Doctor',
      isCenter: true,
    ),
    SpNavDestination(icon: Icons.eco_outlined, label: 'My Garden'),
    SpNavDestination(icon: Icons.person_outline, label: 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: SizedBox(
        height: _totalHeight,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: _sheetInset,
              right: _sheetInset,
              top: _sheetTop,
              bottom: _sheetBottomGap,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: SpColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(_sheetRadius),
                  boxShadow: const [
                    BoxShadow(
                      color: SpColors.cardShadow,
                      blurRadius: 18,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: _sheetInset,
              right: _sheetInset,
              top: 0,
              bottom: _sheetBottomGap,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < destinations.length; i++)
                    destinations[i].isCenter
                        ? _AiDoctorSlot(
                            destination: destinations[i],
                            label: _labelFor(i),
                            selected: selectedIndex == i,
                            circleSize: _circleSize,
                            ringWidth: _circleRing,
                            onTap: () => _handleTap(i),
                          )
                        : _NavDestination(
                            destination: destinations[i],
                            label: _labelFor(i),
                            selected: selectedIndex == i,
                            onTap: () => _handleTap(i),
                          ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _handleTap(int index) {
    if (index != selectedIndex) HapticFeedback.selectionClick();
    onTap(index);
  }

  String _labelFor(int index) {
    final custom = labels;
    if (custom != null && index < custom.length) return custom[index];
    return destinations[index].label;
  }
}

class SpNavDestination {
  const SpNavDestination({
    required this.icon,
    required this.label,
    this.isCenter = false,
  });

  final IconData icon;
  final String label;

  final bool isCenter;
}

class _NavDestination extends StatelessWidget {
  const _NavDestination({
    required this.destination,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final SpNavDestination destination;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color tint = selected ? SpColors.primary : SpColors.onSurfaceVariant;
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        child: InkWell(
          onTap: onTap,
          customBorder: const StadiumBorder(),
          child: Padding(
            padding: const EdgeInsets.only(top: 26),
            child: Column(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOut,
                  width: 46,
                  height: 30,
                  decoration: BoxDecoration(
                    color:
                        selected ? SpColors.primaryFixed : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(destination.icon, size: 22, color: tint),
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SpTypography.labelSm.copyWith(
                    color: tint,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AiDoctorSlot extends StatelessWidget {
  const _AiDoctorSlot({
    required this.destination,
    required this.label,
    required this.selected,
    required this.circleSize,
    required this.ringWidth,
    required this.onTap,
  });

  final SpNavDestination destination;
  final String label;
  final bool selected;
  final double circleSize;
  final double ringWidth;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color labelColor = selected ? SpColors.primary : SpColors.onSurface;
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOut,
                width: circleSize,
                height: circleSize,
                decoration: BoxDecoration(
                  color: SpColors.surfaceContainerLowest,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color:
                          selected ? SpColors.ctaShadow : SpColors.softShadow,
                      blurRadius: selected ? 16 : 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                padding: EdgeInsets.all(ringWidth),
                child: const DecoratedBox(
                  decoration: BoxDecoration(
                    color: SpColors.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.document_scanner,
                    size: 24,
                    color: SpColors.onPrimary,
                  ),
                ),
              ),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: SpTypography.labelSm.copyWith(
                  color: labelColor,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
