import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Small motion pieces used across the app: cards that lift and press,
/// icons that pop, items that slide in, and the page transition.

/// Lifts a little under the mouse and sinks when pressed, then springs
/// back. Taps still reach the child (an InkWell or button inside).
class SpPress extends StatefulWidget {
  const SpPress({
    super.key,
    required this.child,
    this.lift = 4,
    this.pressedScale = 0.96,
    this.hoverScale = 1.015,
    this.borderRadius = const BorderRadius.all(Radius.circular(18)),
    this.shadow = true,
  });

  final Widget child;

  /// How far it rises under the mouse, in pixels.
  final double lift;
  final double pressedScale;
  final double hoverScale;
  final BorderRadius borderRadius;

  /// A soft shadow grows under it while it is raised.
  final bool shadow;

  @override
  State<SpPress> createState() => _SpPressState();
}

class _SpPressState extends State<SpPress> {
  bool _hover = false;
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final scale = _down
        ? widget.pressedScale
        : _hover
            ? widget.hoverScale
            : 1.0;
    final up = _hover && !_down;
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() {
        _hover = false;
        _down = false;
      }),
      child: Listener(
        onPointerDown: (_) => setState(() => _down = true),
        onPointerUp: (_) => setState(() => _down = false),
        onPointerCancel: (_) => setState(() => _down = false),
        child: AnimatedScale(
          scale: scale,
          duration: Duration(milliseconds: _down ? 90 : 420),
          curve: _down ? Curves.easeOut : Curves.elasticOut,
          child: AnimatedSlide(
            offset: Offset(0, up ? -widget.lift / 200 : 0),
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              decoration: BoxDecoration(
                borderRadius: widget.borderRadius,
                boxShadow: widget.shadow && up
                    ? const [
                        BoxShadow(
                          color: Color(0x22000000),
                          blurRadius: 22,
                          offset: Offset(0, 10),
                        ),
                      ]
                    : const [],
              ),
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}

/// Swaps between two icons with a springy pop and a small turn, e.g. an
/// empty heart becoming a full one.
class SpPopIcon extends StatelessWidget {
  const SpPopIcon({
    super.key,
    required this.on,
    required this.onIcon,
    required this.offIcon,
    required this.color,
    this.size = 20,
  });

  final bool on;
  final IconData onIcon;
  final IconData offIcon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 520),
      switchInCurve: Curves.elasticOut,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: (child, a) => ScaleTransition(
        scale: Tween(begin: 0.2, end: 1.0).animate(a),
        child: RotationTransition(
          turns: Tween(begin: -0.12, end: 0.0).animate(a),
          child: child,
        ),
      ),
      child: Icon(
        on ? onIcon : offIcon,
        key: ValueKey(on),
        color: color,
        size: size,
      ),
    );
  }
}

/// Spins its child a quarter turn and pulses it each time [onTap] runs,
/// e.g. the round "+" add-to-cart button.
class SpSpinTap extends StatefulWidget {
  const SpSpinTap({super.key, required this.child, required this.onTap});

  final Widget child;
  final VoidCallback onTap;

  @override
  State<SpSpinTap> createState() => _SpSpinTapState();
}

class _SpSpinTapState extends State<SpSpinTap>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
  );

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _tap() {
    _c.forward(from: 0);
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      customBorder: const CircleBorder(),
      onTap: _tap,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, child) {
          final t = _c.value;
          // Out to 1.25 and back, while turning a quarter.
          final pulse = 1 + 0.25 * math.sin(t * math.pi);
          return Transform.rotate(
            angle: Curves.easeOutBack.transform(t) * math.pi / 2,
            child: Transform.scale(scale: pulse, child: child),
          );
        },
        child: widget.child,
      ),
    );
  }
}

/// Fades and slides its child up into place once, after a delay that
/// grows with [index] so a list comes in one item after another.
class SpEntrance extends StatefulWidget {
  const SpEntrance({
    super.key,
    required this.child,
    this.index = 0,
    this.step = const Duration(milliseconds: 30),
    this.maxDelay = const Duration(milliseconds: 180),
    this.from = const Offset(0, 0.08),
    this.animate = true,
  });

  final Widget child;
  final int index;
  final Duration step;
  final Duration maxDelay;

  /// Where it starts, as a fraction of its own size.
  final Offset from;

  /// False: shown in place at once (e.g. items scrolled into view later).
  final bool animate;

  @override
  State<SpEntrance> createState() => _SpEntranceState();
}

class _SpEntranceState extends State<SpEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
  );
  late final Animation<double> _a =
      CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);

  @override
  void initState() {
    super.initState();
    if (!widget.animate) {
      _c.value = 1;
      return;
    }
    final wait = widget.step * widget.index;
    Future.delayed(wait > widget.maxDelay ? widget.maxDelay : wait, () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _a,
      child: SlideTransition(
        position: Tween(begin: widget.from, end: Offset.zero).animate(_a),
        child: widget.child,
      ),
    );
  }
}

/// Opening a page: the new one fades in while rising slightly and
/// growing from 97%; the old one fades back a little.
class SpPageTransitions extends PageTransitionsBuilder {
  const SpPageTransitions();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final inA = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    return FadeTransition(
      opacity: inA,
      child: SlideTransition(
        position:
            Tween(begin: const Offset(0, 0.02), end: Offset.zero).animate(inA),
        child: child,
      ),
    );
  }
}

/// For every button in the theme: the label grows a touch under the mouse
/// and squeezes when pressed, then springs back.
Widget spButtonForeground(
  BuildContext context,
  Set<WidgetState> states,
  Widget? child,
) {
  final pressed = states.contains(WidgetState.pressed);
  final hovered = states.contains(WidgetState.hovered);
  return AnimatedScale(
    scale: pressed
        ? 0.92
        : hovered
            ? 1.05
            : 1.0,
    duration: Duration(milliseconds: pressed ? 80 : 380),
    curve: pressed ? Curves.easeOut : Curves.elasticOut,
    child: child,
  );
}

/// Bounces its child (a jump with a little wobble) each time [selected]
/// turns true, e.g. a menu icon when its page opens.
class SpSelectBounce extends StatefulWidget {
  const SpSelectBounce({
    super.key,
    required this.selected,
    required this.child,
  });

  final bool selected;
  final Widget child;

  @override
  State<SpSelectBounce> createState() => _SpSelectBounceState();
}

class _SpSelectBounceState extends State<SpSelectBounce>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  );

  @override
  void didUpdateWidget(SpSelectBounce old) {
    super.didUpdateWidget(old);
    if (widget.selected && !old.selected) _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        final t = _c.value;
        // Up and back down, growing at the top, with a fading wobble.
        final jump = math.sin(t * math.pi);
        final wobble = math.sin(t * math.pi * 4) * (1 - t) * 0.18;
        return Transform.translate(
          offset: Offset(0, -6 * jump),
          child: Transform.rotate(
            angle: wobble,
            child: Transform.scale(scale: 1 + 0.22 * jump, child: child),
          ),
        );
      },
      child: widget.child,
    );
  }
}

/// What an icon does when it is pointed at or tapped.
enum SpIconMotion {
  /// Swings like a ringing bell.
  ring,

  /// Bobs up and tilts, like a speech bubble.
  bob,

  /// Beats twice, like a heart.
  beat,

  /// Hops up and down.
  hop,

  /// Shakes side to side, like a shopping bag.
  shake,

  /// One full turn.
  spin,
}

/// Plays [motion] on its child each time [trigger] changes (count hovers
/// and taps into it).
class SpIconPlay extends StatefulWidget {
  const SpIconPlay({
    super.key,
    required this.trigger,
    required this.motion,
    required this.child,
  });

  final int trigger;
  final SpIconMotion motion;
  final Widget child;

  @override
  State<SpIconPlay> createState() => _SpIconPlayState();
}

class _SpIconPlayState extends State<SpIconPlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 750),
  );

  @override
  void didUpdateWidget(SpIconPlay old) {
    super.didUpdateWidget(old);
    if (widget.trigger != old.trigger) _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (context, child) {
        final t = _c.value;
        final fade = 1 - t; // every motion settles by the end
        switch (widget.motion) {
          case SpIconMotion.ring:
            return Transform.rotate(
              alignment: Alignment.topCenter,
              angle: math.sin(t * math.pi * 6) * 0.45 * fade,
              child: child,
            );
          case SpIconMotion.bob:
            return Transform.translate(
              offset: Offset(0, -5 * math.sin(t * math.pi)),
              child: Transform.rotate(
                angle: math.sin(t * math.pi * 3) * 0.2 * fade,
                child: child,
              ),
            );
          case SpIconMotion.beat:
            final b = math.max(0.0, math.sin(t * math.pi * 4));
            return Transform.scale(scale: 1 + 0.28 * b * fade, child: child);
          case SpIconMotion.hop:
            final h = (math.sin(t * math.pi * 2)).abs();
            return Transform.translate(
              offset: Offset(0, -6 * h * fade),
              child: child,
            );
          case SpIconMotion.shake:
            return Transform.translate(
              offset: Offset(math.sin(t * math.pi * 8) * 4 * fade, 0),
              child: Transform.rotate(
                angle: math.sin(t * math.pi * 8) * 0.12 * fade,
                child: child,
              ),
            );
          case SpIconMotion.spin:
            return Transform.rotate(
              angle: Curves.easeInOutBack.transform(t) * 2 * math.pi,
              child: child,
            );
        }
      },
    );
  }
}

/// A count bubble that pops in with a spring whenever its number changes.
class SpBadgePop extends StatelessWidget {
  const SpBadgePop({super.key, required this.child, required this.value});

  final Widget child;
  final Object value;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 600),
      switchInCurve: Curves.elasticOut,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
      child: KeyedSubtree(key: ValueKey(value), child: child),
    );
  }
}

/// A rings that keeps growing out of its child and fading, like a pulse
/// (an unread dot, the plant-doctor button).
class SpPulseRing extends StatefulWidget {
  const SpPulseRing({
    super.key,
    required this.child,
    required this.color,
    this.size = 10,
    this.grow = 2.4,
    this.period = const Duration(milliseconds: 1600),
    this.pulses = 3,
  });

  final Widget child;
  final Color color;

  /// The child's size; the ring starts there.
  final double size;

  /// How many times bigger the ring gets before it fades out.
  final double grow;
  final Duration period;

  /// How many times it pulses after it appears.
  final int pulses;

  @override
  State<SpPulseRing> createState() => _SpPulseRingState();
}

class _SpPulseRingState extends State<SpPulseRing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: widget.period);
  int _done = 0;

  @override
  void initState() {
    super.initState();
    _c.addStatusListener((s) {
      if (s == AnimationStatus.completed && ++_done < widget.pulses) {
        _c.forward(from: 0);
      }
    });
    _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        // The ring draws outside the child without taking up room.
        Positioned.fill(
          child: RepaintBoundary(
            child: IgnorePointer(
              child: OverflowBox(
                maxWidth: double.infinity,
                maxHeight: double.infinity,
                child: AnimatedBuilder(
                  animation: _c,
                  builder: (context, _) {
                    final t = Curves.easeOut.transform(_c.value);
                    final d = widget.size * (1 + (widget.grow - 1) * t);
                    return Container(
                      width: d,
                      height: d,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: widget.color.withValues(alpha: 0.6 * (1 - t)),
                          width: 2,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
        widget.child,
      ],
    );
  }
}
