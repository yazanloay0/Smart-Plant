import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_typography.dart';

// Palestinian palette (self-contained, same as the screens).
class _Pal {
  static const card = Color(0xFFFFFBF2);
  static const stone = Color(0xFFEDE3CF);
  static const ink = Color(0xFF1F1B16);
  static const red = Color(0xFFA8232B);
  static const green = Color(0xFF2F6B3F);
  static const muted = Color(0xFF6B6254);
}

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
  static const double _sheetRadius = 16;
  static const double _circleSize = 60;
  static const double _circleRing = 4;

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
    final rtl = Directionality.of(context) == TextDirection.rtl;

    return SafeArea(
      top: false,
      child: SizedBox(
        height: _totalHeight,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Flat ink-bordered sheet with a hard (no blur) shadow that
            // flips in RTL.
            Positioned(
              left: _sheetInset,
              right: _sheetInset,
              top: _sheetTop,
              bottom: _sheetBottomGap,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: _Pal.card,
                  borderRadius: BorderRadius.circular(_sheetRadius),
                  border: Border.all(color: _Pal.ink, width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: _Pal.ink,
                      offset: Offset(rtl ? -3 : 3, 3),
                      blurRadius: 0,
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
                            rtl: rtl,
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
    final Color tint = selected ? _Pal.red : _Pal.muted;
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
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
                    color: selected ? _Pal.stone : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: selected ? _Pal.ink : Colors.transparent,
                      width: 1.2,
                    ),
                  ),
                  child: Icon(destination.icon, size: 22, color: tint),
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SpTypography.labelSm.copyWith(
                    color: selected ? _Pal.ink : _Pal.muted,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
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
    required this.rtl,
    required this.onTap,
  });

  final SpNavDestination destination;
  final String label;
  final bool selected;
  final double circleSize;
  final double ringWidth;
  final bool rtl;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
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
                  color: _Pal.card,
                  shape: BoxShape.circle,
                  border: Border.all(color: _Pal.ink, width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: _Pal.ink,
                      offset: Offset(rtl ? -3 : 3, 3),
                      blurRadius: 0,
                    ),
                  ],
                ),
                padding: EdgeInsets.all(ringWidth),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: selected ? _Pal.red : _Pal.green,
                    shape: BoxShape.circle,
                    border: Border.all(color: _Pal.ink, width: 1.2),
                  ),
                  child: const Icon(
                    Icons.document_scanner,
                    size: 24,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: SpTypography.labelSm.copyWith(
                  color: selected ? _Pal.red : _Pal.ink,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
