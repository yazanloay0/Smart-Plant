import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Palestinian-inspired palette shared by the auth screens:
/// warm limestone paper, tatreez red, flag/olive green and ink black.
class SpPal {
  static const paper = Color(0xFFF7F1E5);
  static const card = Color(0xFFFFFBF2);
  static const stone = Color(0xFFEDE3CF);
  static const ink = Color(0xFF1F1B16);
  static const red = Color(0xFFA8232B);
  static const green = Color(0xFF2F6B3F);
  static const muted = Color(0xFF6B6254);
}

/// Classic 8-point star motif, stitched as little X's like real tatreez.
const List<String> _kStar = [
  '....#....',
  '..#.#.#..',
  '...###...',
  '.#.###.#.',
  '#########',
  '.#.###.#.',
  '...###...',
  '..#.#.#..',
  '....#....',
];

/// A horizontal tatreez strip. Fills the available width and centres the
/// repeating star pattern (symmetrical, so it looks right in LTR and RTL).
class SpTatreezBand extends StatelessWidget {
  const SpTatreezBand({super.key, this.cell = 3});

  final double cell;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: cell * (_kStar.length + 2),
      width: double.infinity,
      child: CustomPaint(painter: _TatreezPainter(cell)),
    );
  }
}

class _TatreezPainter extends CustomPainter {
  _TatreezPainter(this.cell);

  final double cell;

  @override
  void paint(Canvas canvas, Size size) {
    const n = 9;
    const gap = 3;
    final unit = (n + gap) * cell;
    final count = ((size.width + gap * cell) / unit).floor();
    if (count < 1) return;
    final total = count * unit - gap * cell;
    final startX = (size.width - total) / 2;
    final top = cell;

    final rail = Paint()
      ..color = SpPal.ink
      ..strokeWidth = 1;
    canvas.drawLine(const Offset(0, 0.5), Offset(size.width, 0.5), rail);
    canvas.drawLine(
      Offset(0, size.height - 0.5),
      Offset(size.width, size.height - 0.5),
      rail,
    );

    void stitch(double x, double y, Color color) {
      final p = Paint()
        ..color = color
        ..strokeWidth = cell * 0.3
        ..strokeCap = StrokeCap.round;
      final i = cell * 0.12;
      canvas.drawLine(
          Offset(x + i, y + i), Offset(x + cell - i, y + cell - i), p);
      canvas.drawLine(
          Offset(x + cell - i, y + i), Offset(x + i, y + cell - i), p);
    }

    for (var k = 0; k < count; k++) {
      final x0 = startX + k * unit;
      final color = k.isEven ? SpPal.red : SpPal.ink;
      for (var r = 0; r < n; r++) {
        for (var c = 0; c < n; c++) {
          if (_kStar[r][c] == '#') {
            stitch(x0 + c * cell, top + r * cell, color);
          }
        }
      }
      if (k < count - 1) {
        stitch(x0 + (n + 1) * cell, top + 4 * cell, SpPal.green);
      }
    }
  }

  @override
  bool shouldRepaint(_TatreezPainter old) => old.cell != cell;
}

/// Arched top, like the windows and doorways of old Palestinian stone houses.
Path spArchPath(Size size) {
  final archH = math.min(size.width * 0.45, size.height * 0.45);
  return Path()
    ..moveTo(0, archH)
    ..arcTo(Rect.fromLTWH(0, 0, size.width, archH * 2), math.pi, math.pi, false)
    ..lineTo(size.width, size.height)
    ..lineTo(0, size.height)
    ..close();
}

class SpArchClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) => spArchPath(size);

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

/// Ink outline so the arch stays visible even when the photo has a white sky.
class SpArchBorderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      spArchPath(size),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = SpPal.ink,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
