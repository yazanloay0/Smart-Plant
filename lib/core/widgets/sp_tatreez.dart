import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_typography.dart';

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
  static const amber = Color(0xFFB7791F);

  /// Indigo thread, used for the engineer pages.
  static const indigo = Color(0xFF2E4A7D);
}

/// Traditional motifs, each a 9 x 9 cross-stitch grid.
enum SpTatreezPattern {
  /// Eight-point star (Bethlehem star), the default.
  star,

  /// Cypress tree (السرو), used for garden pages.
  cypress,

  /// Diamond / camel's eye, used for the store.
  diamond,

  /// Carnation flower (القرنفل), used for care and help pages.
  flower,
}

const Map<SpTatreezPattern, List<String>> _kPatterns = {
  SpTatreezPattern.star: [
    '....#....',
    '..#.#.#..',
    '...###...',
    '.#.###.#.',
    '#########',
    '.#.###.#.',
    '...###...',
    '..#.#.#..',
    '....#....',
  ],
  SpTatreezPattern.cypress: [
    '....#....',
    '...###...',
    '..#####..',
    '...###...',
    '..#####..',
    '.#######.',
    '..#####..',
    '....#....',
    '...###...',
  ],
  SpTatreezPattern.diamond: [
    '....#....',
    '...#.#...',
    '..#.#.#..',
    '.#.###.#.',
    '#.#####.#',
    '.#.###.#.',
    '..#.#.#..',
    '...#.#...',
    '....#....',
  ],
  SpTatreezPattern.flower: [
    '.#.....#.',
    '..#...#..',
    '...#.#...',
    '.#.###.#.',
    '..#####..',
    '.#.###.#.',
    '...#.#...',
    '..#...#..',
    '.#.....#.',
  ],
};

/// A horizontal tatreez strip. Fills the available width and centres the
/// repeating motif (symmetrical, so it looks right in LTR and RTL).
class SpTatreezBand extends StatelessWidget {
  const SpTatreezBand({
    super.key,
    this.cell = 3,
    this.pattern = SpTatreezPattern.star,
    this.tint,
  }) : subtle = false;

  /// Thin, pale stitch line for the inside of the app; the full band is
  /// kept for the welcome and sign-in screens. [cell] is ignored.
  const SpTatreezBand.subtle({
    super.key,
    double cell = 0,
    this.pattern = SpTatreezPattern.star,
    this.tint,
  })  : cell = 1.3,
        subtle = true;

  final double cell;
  final SpTatreezPattern pattern;
  final bool subtle;

  /// One thread colour for every stitch (for bands on coloured headers).
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final band = RepaintBoundary(
      child: SizedBox(
        height: cell * 11,
        width: double.infinity,
        child: CustomPaint(
          painter: _TatreezPainter(cell, _kPatterns[pattern]!,
              rails: !subtle, tint: tint),
        ),
      ),
    );
    return subtle ? Opacity(opacity: 0.55, child: band) : band;
  }
}

class _TatreezPainter extends CustomPainter {
  _TatreezPainter(this.cell, this.grid, {this.rails = true, this.tint});

  final double cell;
  final List<String> grid;
  final bool rails;
  final Color? tint;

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

    if (rails) {
      final rail = Paint()
        ..color = SpPal.ink
        ..strokeWidth = 1;
      canvas.drawLine(const Offset(0, 0.5), Offset(size.width, 0.5), rail);
      canvas.drawLine(
        Offset(0, size.height - 0.5),
        Offset(size.width, size.height - 0.5),
        rail,
      );
    }

    // One paint reused for every stitch so a full band allocates nothing.
    final stitchPaint = Paint()
      ..strokeWidth = cell * 0.3
      ..strokeCap = StrokeCap.round;
    final i = cell * 0.12;

    void stitch(double x, double y, Color color) {
      stitchPaint.color = color;
      canvas.drawLine(Offset(x + i, y + i), Offset(x + cell - i, y + cell - i),
          stitchPaint);
      canvas.drawLine(Offset(x + cell - i, y + i), Offset(x + i, y + cell - i),
          stitchPaint);
    }

    for (var k = 0; k < count; k++) {
      final x0 = startX + k * unit;
      final color = tint ?? (k.isEven ? SpPal.red : SpPal.ink);
      for (var r = 0; r < n; r++) {
        for (var c = 0; c < n; c++) {
          if (grid[r][c] == '#') {
            stitch(x0 + c * cell, top + r * cell, color);
          }
        }
      }
      if (k < count - 1) {
        stitch(x0 + (n + 1) * cell, top + 4 * cell, tint ?? SpPal.green);
      }
    }
  }

  @override
  bool shouldRepaint(_TatreezPainter old) =>
      old.cell != cell || old.grid != grid || old.tint != tint;
}

/// A single motif, drawn large as an emblem (page headers).
class SpTatreezMotif extends StatelessWidget {
  const SpTatreezMotif({
    super.key,
    this.pattern = SpTatreezPattern.star,
    this.cell = 6,
    this.color = SpPal.red,
  });

  final SpTatreezPattern pattern;
  final double cell;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: cell * 9,
      child: CustomPaint(
        painter: _MotifPainter(cell, _kPatterns[pattern]!, color),
      ),
    );
  }
}

class _MotifPainter extends CustomPainter {
  _MotifPainter(this.cell, this.grid, this.color);

  final double cell;
  final List<String> grid;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = cell * 0.28
      ..strokeCap = StrokeCap.round;
    final i = cell * 0.14;
    for (var r = 0; r < grid.length; r++) {
      for (var c = 0; c < grid[r].length; c++) {
        if (grid[r][c] != '#') continue;
        final x = c * cell, y = r * cell;
        canvas.drawLine(
            Offset(x + i, y + i), Offset(x + cell - i, y + cell - i), p);
        canvas.drawLine(
            Offset(x + cell - i, y + i), Offset(x + i, y + cell - i), p);
      }
    }
  }

  @override
  bool shouldRepaint(_MotifPainter old) =>
      old.cell != cell || old.grid != grid || old.color != color;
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
        ..strokeWidth = 1
        ..color = SpPal.ink.withValues(alpha: 0.35),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ───────────────────────── Shared page kit ─────────────────────────
// Quiet building blocks: flat paper cards with a hairline edge, plain icons,
// one weight of heading. Tatreez is kept for the welcome / sign-in screens
// and a thin line at the top of pages.

/// Hairline used for card edges and dividers.
const Color kSpLine = Color(0x26201B16);

/// Flat card with a hairline edge. [width] and [shadow] are accepted for
/// older call sites but cards no longer carry heavy outlines or shadows.
BoxDecoration spInkCard({
  Color color = SpPal.card,
  double radius = 12,
  double width = 1,
  List<BoxShadow>? shadow,
}) {
  return BoxDecoration(
    color: color,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: kSpLine),
  );
}

/// Kept so existing calls compile; cards are flat now.
List<BoxShadow> spHardShadow(BuildContext context, [double d = 4]) => const [];

/// A page's main panel: a slightly larger flat card.
class SpEmbroideredPanel extends StatelessWidget {
  const SpEmbroideredPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color = SpPal.card,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding.add(const EdgeInsets.all(4)),
      decoration: spInkCard(color: color, radius: 14),
      child: child,
    );
  }
}

/// Page title, optional line under it, optional action on the side.
class SpPageHeading extends StatelessWidget {
  const SpPageHeading({
    super.key,
    required this.title,
    this.eyebrow,
    this.subtitle,
    this.trailing,
    this.pattern = SpTatreezPattern.star,
  });

  final String title;
  final String? eyebrow;
  final String? subtitle;
  final Widget? trailing;
  final SpTatreezPattern pattern;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (eyebrow != null) ...[
          Text(
            eyebrow!,
            style: SpTypography.labelMd.copyWith(color: SpPal.muted),
          ),
          const SizedBox(height: 2),
        ],
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Text(
                title,
                style: SpTypography.headlineLgMobile.copyWith(
                  color: SpPal.ink,
                ),
              ),
            ),
            if (trailing != null) ...[const SizedBox(width: 12), trailing!],
          ],
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(
            subtitle!,
            style: SpTypography.bodyMd.copyWith(color: SpPal.muted),
          ),
        ],
      ],
    );
  }
}

/// Section heading: plain text and an optional action on the side.
class SpSectionTitle extends StatelessWidget {
  const SpSectionTitle({
    super.key,
    required this.title,
    this.icon,
    this.trailing,
  });

  final String title;

  /// Ignored; headings are text only.
  final IconData? icon;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: SpTypography.titleMd.copyWith(color: SpPal.ink),
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

/// Small tinted label (status, count, tag).
class SpInkChip extends StatelessWidget {
  const SpInkChip({
    super.key,
    required this.label,
    this.icon,
    this.iconColor = SpPal.green,
    this.color = SpPal.stone,
    this.textColor = SpPal.ink,
  });

  final String label;
  final IconData? icon;
  final Color iconColor;
  final Color color;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    // A dot instead of a filled circle icon reads calmer.
    final dot = icon == Icons.circle;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color == SpPal.stone ? const Color(0xFFEFE8DA) : color,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: dot ? 8 : 13, color: iconColor),
            const SizedBox(width: 5),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: SpTypography.labelMd.copyWith(color: textColor),
            ),
          ),
        ],
      ),
    );
  }
}

/// Icon in a fixed-size box. With the default background it is just the
/// icon; with a custom [background] it sits in a filled circle (avatars,
/// status marks).
class SpIconBadge extends StatelessWidget {
  const SpIconBadge({
    super.key,
    required this.icon,
    this.color = SpPal.green,
    this.size = 40,
    this.background = SpPal.stone,
  });

  final IconData icon;
  final Color color;
  final double size;
  final Color background;

  @override
  Widget build(BuildContext context) {
    if (background == SpPal.stone) {
      return SizedBox(
        width: size * 0.7,
        height: size,
        child: Icon(icon, size: size * 0.55, color: color),
      );
    }
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: background),
      child: Icon(icon, size: size * 0.5, color: color),
    );
  }
}

/// Button: filled for the main action, outlined when [color] is the card
/// colour (secondary action).
class SpInkButton extends StatelessWidget {
  const SpInkButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.color = SpPal.green,
    this.textColor = Colors.white,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color color;
  final Color textColor;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final secondary = color == SpPal.card || color == SpPal.paper;
    final disabled = onPressed == null;
    return Opacity(
      opacity: disabled ? 0.5 : 1,
      child: Material(
        color: color,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: secondary
              ? const BorderSide(color: Color(0x4D201B16))
              : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
            child: Row(
              mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 18, color: textColor),
                  const SizedBox(width: 8),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SpTypography.labelLg.copyWith(
                      color: textColor,
                      fontWeight: FontWeight.w600,
                    ),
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
