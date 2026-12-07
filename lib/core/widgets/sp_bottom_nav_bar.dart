import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_typography.dart';
import 'sp_tatreez.dart';
import 'sp_motion.dart';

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
  static const double _sheetRadius = 22;
  static const double _circleSize = 60;
  static const double _circleRing = 4;

  /// The green capsule that slides behind the open tab's icon.
  static const double _pillWidth = 54;
  static const double _pillHeight = 34;
  static const double _pillTop = 25;

  static const List<SpNavDestination> destinations = [
    SpNavDestination(
      icon: Icons.home_outlined,
      selectedIcon: Icons.home_rounded,
      label: 'Home',
    ),
    SpNavDestination(
      icon: Icons.shopping_bag_outlined,
      selectedIcon: Icons.shopping_bag,
      label: 'Store',
    ),
    SpNavDestination(
      icon: Icons.document_scanner,
      selectedIcon: Icons.document_scanner,
      label: 'AI Doctor',
      isCenter: true,
    ),
    SpNavDestination(
      icon: Icons.eco_outlined,
      selectedIcon: Icons.eco,
      label: 'My Garden',
    ),
    SpNavDestination(
      icon: Icons.person_outline,
      selectedIcon: Icons.person,
      label: 'Profile',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final n = destinations.length;
    final onCenter = destinations[selectedIndex.clamp(0, n - 1)].isCenter;

    return SafeArea(
      top: false,
      child: SizedBox(
        height: _totalHeight,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Rounded sheet with a soft shadow.
            Positioned(
              left: _sheetInset,
              right: _sheetInset,
              top: _sheetTop,
              bottom: _sheetBottomGap,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: SpPal.card,
                  borderRadius: BorderRadius.circular(_sheetRadius),
                  border: Border.all(color: kSpLine),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x1F000000),
                      blurRadius: 24,
                      offset: Offset(0, 8),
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
              child: LayoutBuilder(
                builder: (context, c) {
                  final slot = c.maxWidth / n;
                  // Row puts the first tab on the right in Arabic.
                  final visual = rtl ? n - 1 - selectedIndex : selectedIndex;
                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      AnimatedPositioned(
                        duration: const Duration(milliseconds: 480),
                        curve: Curves.easeOutBack,
                        left: visual * slot + (slot - _pillWidth) / 2,
                        top: _pillTop,
                        width: _pillWidth,
                        height: _pillHeight,
                        child: AnimatedOpacity(
                          opacity: onCenter ? 0 : 1,
                          duration: const Duration(milliseconds: 200),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              gradient: const LinearGradient(
                                colors: [SpPal.green, Color(0xFF3F8A55)],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: SpPal.green.withValues(alpha: 0.35),
                                  blurRadius: 12,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (var i = 0; i < n; i++)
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
                    ],
                  );
                },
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
    IconData? selectedIcon,
    this.isCenter = false,
  }) : selectedIcon = selectedIcon ?? icon;

  final IconData icon;

  /// The filled icon shown while the tab is open.
  final IconData selectedIcon;
  final String label;

  final bool isCenter;
}

/// A tab: its icon turns filled and white with a pop and a jump when it
/// opens (the green capsule slides in behind it), and squeezes when
/// pressed.
class _NavDestination extends StatefulWidget {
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
  State<_NavDestination> createState() => _NavDestinationState();
}

class _NavDestinationState extends State<_NavDestination> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final selected = widget.selected;
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: widget.label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => setState(() => _down = true),
          onTapCancel: () => setState(() => _down = false),
          onTapUp: (_) => setState(() => _down = false),
          onTap: widget.onTap,
          child: AnimatedScale(
            scale: _down ? 0.85 : 1,
            duration: Duration(milliseconds: _down ? 80 : 420),
            curve: _down ? Curves.easeOut : Curves.elasticOut,
            child: Padding(
              padding: const EdgeInsets.only(top: 25),
              child: Column(
                children: [
                  SizedBox(
                    height: SpBottomNavBar._pillHeight,
                    child: Center(
                      child: SpSelectBounce(
                        selected: selected,
                        child: SpPopIcon(
                          on: selected,
                          onIcon: widget.destination.selectedIcon,
                          offIcon: widget.destination.icon,
                          color: selected ? Colors.white : SpPal.muted,
                          size: 23,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 3),
                  AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 220),
                    style: SpTypography.labelSm.copyWith(
                      color: selected ? SpPal.green : SpPal.muted,
                      fontWeight: selected ? FontWeight.w900 : FontWeight.w500,
                    ),
                    child: Text(
                      widget.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The raised plant-doctor button in the middle: a ring keeps pulsing out
/// of it, it squeezes when pressed, and its icon spins when it opens.
class _AiDoctorSlot extends StatefulWidget {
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
  State<_AiDoctorSlot> createState() => _AiDoctorSlotState();
}

class _AiDoctorSlotState extends State<_AiDoctorSlot> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final selected = widget.selected;
    final color = selected ? SpPal.red : SpPal.green;
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: widget.label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => setState(() => _down = true),
          onTapCancel: () => setState(() => _down = false),
          onTapUp: (_) => setState(() => _down = false),
          onTap: widget.onTap,
          child: Column(
            children: [
              AnimatedScale(
                scale: _down ? 0.88 : 1,
                duration: Duration(milliseconds: _down ? 80 : 450),
                curve: _down ? Curves.easeOut : Curves.elasticOut,
                child: SpPulseRing(
                  color: color,
                  size: widget.circleSize,
                  grow: 1.35,
                  period: const Duration(milliseconds: 2000),
                  child: Container(
                    width: widget.circleSize,
                    height: widget.circleSize,
                    decoration: BoxDecoration(
                      color: SpPal.card,
                      shape: BoxShape.circle,
                      border: Border.all(color: kSpLine),
                      boxShadow: [
                        BoxShadow(
                          color: color.withValues(alpha: 0.35),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    padding: EdgeInsets.all(widget.ringWidth),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: selected
                              ? [SpPal.red, const Color(0xFFD0453F)]
                              : [SpPal.green, const Color(0xFF3F8A55)],
                        ),
                      ),
                      child: AnimatedRotation(
                        turns: selected ? 1 : 0,
                        duration: const Duration(milliseconds: 700),
                        curve: Curves.easeOutBack,
                        child: Icon(
                          widget.destination.icon,
                          size: 24,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                widget.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: SpTypography.labelSm.copyWith(
                  color: selected ? SpPal.red : SpPal.ink,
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
