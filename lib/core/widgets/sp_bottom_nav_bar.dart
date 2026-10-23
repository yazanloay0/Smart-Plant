import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Floating bottom navigation bar - Flutter port of the home-mock tab bar:
/// Home | Store | **AI Doctor** (raised center) | My Garden | Profile.
///
/// Why hand-rolled instead of [NavigationBar]: the mock's center action is a
/// 60 dp circle that overlaps the bar's top edge, wrapped in a white ring -
/// no stock Material bar can express that. So this widget is a [Stack]:
/// first the floating white sheet, then the five destinations painted on top.
///
/// Geometry (measured off the 390 dp mock):
///  * total widget height 106 dp; the white sheet spans y 20->96 (76 dp tall),
///    28 dp corner radius, 16 dp side insets, floating 10 dp above the bottom
///  * the AI Doctor circle starts at y 0, so ~40 % of it rises above the sheet
///  * side items use a 32 dp top padding, putting every label on one shared
///    baseline: 32 (pad) + 24 (icon) + 4 (gap) = 60 = circle height
class SpBottomNavBar extends StatelessWidget {
  const SpBottomNavBar({
    super.key,
    required this.selectedIndex,
    required this.onTap,
  });

  /// Index of the active destination (0-based, matches the tap indices).
  final int selectedIndex;

  /// Called with the tapped destination index (0 = Home ... 4 = Profile).
  final ValueChanged<int> onTap;

  static const double _totalHeight = 106;
  static const double _sheetTop = 20;
  static const double _sheetBottomGap = 10;
  static const double _sheetInset = 16;
  static const double _sheetRadius = 28;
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
            // -- Layer 1: the floating white sheet ------------------------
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
            // -- Layer 2: the five destinations, evenly spread ------------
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
                            selected: selectedIndex == i,
                            circleSize: _circleSize,
                            ringWidth: _circleRing,
                            onTap: () => _handleTap(i),
                          )
                        : _NavDestination(
                            destination: destinations[i],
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
}

/// Immutable description of one destination (icon + label + center flag).
class SpNavDestination {
  const SpNavDestination({
    required this.icon,
    required this.label,
    this.isCenter = false,
  });

  final IconData icon;
  final String label;

  /// The raised AI Doctor slot is laid out by [_AiDoctorSlot] instead of the
  /// regular side-destination builder.
  final bool isCenter;
}

/// A regular side destination: outline icon over an always-visible label.
class _NavDestination extends StatelessWidget {
  const _NavDestination({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final SpNavDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // Mock: active = brand green + bold, inactive = muted gray-green.
    final Color tint = selected ? SpColors.primary : SpColors.onSurfaceVariant;
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        child: InkWell(
          onTap: onTap,
          customBorder: const StadiumBorder(),
          child: Padding(
            // 32 top + 24 icon + 4 gap = 60 -> label baseline matches the
            // AI Doctor slot (whose circle is exactly 60 dp tall).
            padding: const EdgeInsets.only(top: 32),
            child: Column(
              children: [
                Icon(destination.icon, size: 24, color: tint),
                const SizedBox(height: 4),
                Text(
                  destination.label,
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

/// The raised center slot: a white-ringed, dark-green circle holding the
/// scan icon, floating over the sheet's top edge, label right beneath it.
class _AiDoctorSlot extends StatelessWidget {
  const _AiDoctorSlot({
    required this.destination,
    required this.selected,
    required this.circleSize,
    required this.ringWidth,
    required this.onTap,
  });

  final SpNavDestination destination;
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
              Container(
                width: circleSize,
                height: circleSize,
                decoration: const BoxDecoration(
                  color: SpColors.surfaceContainerLowest, // white ring
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: SpColors.ctaShadow,
                      blurRadius: 12,
                      offset: Offset(0, 5),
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
                destination.label,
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
