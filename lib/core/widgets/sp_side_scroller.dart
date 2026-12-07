import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'sp_tatreez.dart';
import 'sp_motion.dart';

/// A row that goes left and right: swipe on phones; with a mouse, drag it,
/// use Shift + wheel over it, or press the arrow buttons on its sides.
class SpSideScroller extends StatefulWidget {
  const SpSideScroller({
    super.key,
    required this.height,
    required this.itemCount,
    required this.itemBuilder,
    this.gap = 12,
    this.padding = 20,
  });

  final double height;
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final double gap;
  final double padding;

  @override
  State<SpSideScroller> createState() => _SpSideScrollerState();
}

class _SpSideScrollerState extends State<SpSideScroller> {
  final _ctrl = ScrollController();

  /// Items slide in only while the row first appears; ones built later
  /// by scrolling show at once.
  final _born = DateTime.now();
  bool _atStart = true;
  bool _atEnd = false;

  @override
  void initState() {
    super.initState();
    _ctrl.addListener(_update);
    WidgetsBinding.instance.addPostFrameCallback((_) => _update());
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _update() {
    if (!_ctrl.hasClients || !mounted) return;
    final p = _ctrl.position;
    final start = p.pixels <= p.minScrollExtent + 2;
    final end = p.pixels >= p.maxScrollExtent - 2;
    if (start != _atStart || end != _atEnd) {
      setState(() {
        _atStart = start;
        _atEnd = end;
      });
    }
  }

  /// [forward] moves toward the end of the list (left in Arabic).
  void _page(bool forward) {
    if (!_ctrl.hasClients) return;
    final p = _ctrl.position;
    final step = p.viewportDimension * 0.8;
    _ctrl.animateTo(
      (p.pixels + (forward ? step : -step))
          .clamp(p.minScrollExtent, p.maxScrollExtent),
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  /// Shift + mouse wheel, or a sideways trackpad swipe, moves the row. The
  /// plain wheel keeps scrolling the page.
  void _wheel(PointerSignalEvent e) {
    if (e is! PointerScrollEvent || !_ctrl.hasClients) return;
    final p = _ctrl.position;
    if (p.maxScrollExtent <= 0) return;
    final double delta;
    if (e.scrollDelta.dx != 0) {
      delta = e.scrollDelta.dx;
    } else if (HardwareKeyboard.instance.isShiftPressed) {
      delta = e.scrollDelta.dy;
    } else {
      return;
    }
    final target =
        (p.pixels + delta).clamp(p.minScrollExtent, p.maxScrollExtent);
    // Only take the wheel while the row can still move that way, so the
    // page keeps scrolling once the row reaches its end.
    if (target != p.pixels) {
      GestureBinding.instance.pointerSignalResolver.register(e, (_) {
        _ctrl.jumpTo(target);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    Widget arrow({required bool forward}) {
      final hidden = forward ? _atEnd : _atStart;
      // The end of the list is on the left in Arabic.
      final pointsLeft = forward == rtl;
      return AnimatedOpacity(
        duration: const Duration(milliseconds: 150),
        opacity: hidden ? 0 : 1,
        child: IgnorePointer(
          ignoring: hidden,
          child: Material(
            color: Colors.white,
            elevation: 3,
            shadowColor: Colors.black38,
            shape: const CircleBorder(side: BorderSide(color: kSpLine)),
            child: InkWell(
              key: Key(forward ? 'scroll-next' : 'scroll-prev'),
              customBorder: const CircleBorder(),
              onTap: () => _page(forward),
              child: SizedBox(
                width: 42,
                height: 42,
                child: Icon(
                  pointsLeft ? Icons.chevron_left : Icons.chevron_right,
                  color: SpPal.ink,
                  size: 26,
                ),
              ),
            ),
          ),
        ),
      );
    }

    final showArrows = MediaQuery.sizeOf(context).width >= 700;
    return SizedBox(
      height: widget.height,
      child: Stack(
        children: [
          // Re-check the arrows whenever the row's size is known or changes
          // (all items may fit, so there is nothing to scroll).
          NotificationListener<ScrollMetricsNotification>(
            onNotification: (_) {
              WidgetsBinding.instance.addPostFrameCallback((_) => _update());
              return false;
            },
            child: Listener(
              onPointerSignal: _wheel,
              child: ListView.separated(
                controller: _ctrl,
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: widget.padding),
                itemCount: widget.itemCount,
                separatorBuilder: (_, __) => SizedBox(width: widget.gap),
                itemBuilder: (context, i) {
                  return SpEntrance(
                    index: i,
                    from: const Offset(0.12, 0),
                    animate:
                        DateTime.now().difference(_born).inMilliseconds < 900,
                    child: widget.itemBuilder(context, i),
                  );
                },
              ),
            ),
          ),
          if (showArrows) ...[
            PositionedDirectional(
              start: 4,
              top: 0,
              bottom: 0,
              child: Center(child: arrow(forward: false)),
            ),
            PositionedDirectional(
              end: 4,
              top: 0,
              bottom: 0,
              child: Center(child: arrow(forward: true)),
            ),
          ],
        ],
      ),
    );
  }
}
