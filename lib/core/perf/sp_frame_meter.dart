import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show Display;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// Turn the frame meter on for a run:
/// `flutter run --dart-define=SP_PERF=true`.
class SpPerfConfig {
  const SpPerfConfig._();

  static const bool enabled = bool.fromEnvironment('SP_PERF');
}

/// One reading of the frame timings collected by [SpFrameMeter].
class SpFrameStats {
  const SpFrameStats({
    required this.fps,
    required this.averageMs,
    required this.p95Ms,
    required this.worstMs,
    required this.jankPercent,
    required this.budgetMs,
    required this.samples,
  });

  final double fps;
  final double averageMs;
  final double p95Ms;
  final double worstMs;
  final double jankPercent;

  /// Frame time the display can afford at its refresh rate.
  final double budgetMs;

  /// The most recent frame times, oldest first.
  final List<double> samples;

  bool get isSmooth => fps >= 55 || (budgetMs < 12 && fps >= 100);
}

/// A small, cheap overlay that shows how smoothly the app is drawing:
/// frames per second, average and p95 frame time, and the share of frames
/// that missed the display budget.
///
/// It listens to [SchedulerBinding] timings and repaints twice a second at
/// most, so the meter itself stays out of the way.
class SpFrameMeter extends StatefulWidget {
  const SpFrameMeter({
    super.key,
    this.expanded = false,
    this.onClose,
  });

  /// Show the sparkline and the full set of numbers.
  final bool expanded;

  /// Called when the close button is tapped; the meter hides itself when
  /// this is null.
  final VoidCallback? onClose;

  @override
  State<SpFrameMeter> createState() => _SpFrameMeterState();
}

class _SpFrameMeterState extends State<SpFrameMeter> {
  static const int _window = 120;
  static const int _sparkPoints = 60;

  final List<double> _frames = <double>[];
  final ValueNotifier<SpFrameStats> _stats =
      ValueNotifier<SpFrameStats>(_emptyStats());
  Timer? _ticker;
  double _budgetMs = 1000 / 60;
  DateTime _lastFrameAt = DateTime.fromMillisecondsSinceEpoch(0);

  static SpFrameStats _emptyStats() => const SpFrameStats(
        fps: 0,
        averageMs: 0,
        p95Ms: 0,
        worstMs: 0,
        jankPercent: 0,
        budgetMs: 1000 / 60,
        samples: <double>[],
      );

  @override
  void initState() {
    super.initState();
    final display = _firstDisplay();
    final refresh = display?.refreshRate ?? 60;
    if (refresh.isFinite && refresh > 1) _budgetMs = 1000 / refresh;
    SchedulerBinding.instance.addTimingsCallback(_onTimings);
    // Fold the numbers twice a second instead of every frame.
    _ticker = Timer.periodic(const Duration(milliseconds: 500), (_) {
      _publish();
    });
  }

  Display? _firstDisplay() {
    try {
      final views = WidgetsBinding.instance.platformDispatcher.views;
      if (views.isEmpty) return null;
      return views.first.display;
    } catch (_) {
      return null;
    }
  }

  void _onTimings(List<FrameTiming> timings) {
    for (final timing in timings) {
      final ms = (timing.buildDuration + timing.rasterDuration).inMicroseconds /
          1000.0;
      if (ms <= 0) continue;
      _frames.add(ms);
      if (_frames.length > _window) _frames.removeAt(0);
      _lastFrameAt = DateTime.now();
    }
  }

  void _publish() {
    if (!mounted || _frames.isEmpty) return;
    final sorted = List<double>.from(_frames)..sort();
    final total = _frames.fold<double>(0, (sum, value) => sum + value);
    final p95 =
        sorted[math.min(sorted.length - 1, (sorted.length * 0.95).floor())];
    final janky = _frames.where((value) => value > _budgetMs).length;
    final average = total / _frames.length;
    // Only report a rate while frames are still arriving, so an idle screen
    // shows zero instead of a frozen old number.
    final fresh = DateTime.now().difference(_lastFrameAt) <
        const Duration(milliseconds: 1500);
    final fps = fresh && average > 0 ? 1000 / average : 0.0;
    final recent = _frames.length <= _sparkPoints
        ? List<double>.from(_frames)
        : _frames.sublist(_frames.length - _sparkPoints);

    _stats.value = SpFrameStats(
      fps: fps,
      averageMs: average,
      p95Ms: p95,
      worstMs: sorted.last,
      jankPercent: janky * 100 / _frames.length,
      budgetMs: _budgetMs,
      samples: recent,
    );
  }

  @override
  void dispose() {
    _ticker?.cancel();
    SchedulerBinding.instance.removeTimingsCallback(_onTimings);
    _stats.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: ValueListenableBuilder<SpFrameStats>(
        valueListenable: _stats,
        builder: (context, stats, _) {
          final color = _colorFor(stats);
          return Material(
            color: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.fromLTRB(10, 7, 10, 7),
              decoration: BoxDecoration(
                color: const Color(0xCC101613),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 7),
                      Text(
                        '${stats.fps.round()} fps',
                        style: TextStyle(
                          color: color,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '${stats.averageMs.toStringAsFixed(1)} ms',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                      if (widget.onClose != null) ...[
                        const SizedBox(width: 6),
                        InkWell(
                          onTap: widget.onClose,
                          customBorder: const CircleBorder(),
                          child: const Padding(
                            padding: EdgeInsets.all(2),
                            child: Icon(
                              Icons.close_rounded,
                              size: 14,
                              color: Colors.white54,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (widget.expanded) ...[
                    const SizedBox(height: 4),
                    Text(
                      'p95 ${stats.p95Ms.toStringAsFixed(1)} ms   '
                      'peak ${stats.worstMs.toStringAsFixed(1)} ms   '
                      '${stats.jankPercent.toStringAsFixed(0)}% over budget',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 10.5,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: 6),
                    SizedBox(
                      width: 210,
                      height: 26,
                      child: CustomPaint(
                        painter: _SparkPainter(
                          samples: stats.samples,
                          budgetMs: stats.budgetMs,
                          color: color,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Color _colorFor(SpFrameStats stats) {
    if (stats.samples.isEmpty) return const Color(0xFF9AA5A0);
    if (stats.fps >= 55 || stats.averageMs <= stats.budgetMs * 1.15) {
      return const Color(0xFF6BE39C);
    }
    if (stats.averageMs <= stats.budgetMs * 2) {
      return const Color(0xFFFFC66B);
    }
    return const Color(0xFFFF6B6B);
  }
}

class _SparkPainter extends CustomPainter {
  _SparkPainter({
    required this.samples,
    required this.budgetMs,
    required this.color,
  });

  final List<double> samples;
  final double budgetMs;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (samples.isEmpty) return;
    final maxMs = math.max(budgetMs * 2, samples.reduce(math.max));
    final stepX = size.width / math.max(1, samples.length - 1);

    // The display budget is the baseline every bar is compared against.
    final budgetY = size.height - (budgetMs / maxMs) * size.height;
    final budgetPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.16)
      ..strokeWidth = 1;
    canvas.drawLine(
        Offset(0, budgetY), Offset(size.width, budgetY), budgetPaint);

    final path = Path();
    for (var i = 0; i < samples.length; i++) {
      final x = i * stepX;
      final y = size.height - (samples[i] / maxMs) * size.height;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _SparkPainter old) =>
      old.samples != samples || old.budgetMs != budgetMs || old.color != color;
}
