import 'package:flutter/material.dart';

import 'sp_motion.dart';

/// Tiles side by side, as many columns as fit [minTile] wide (one on
/// phones), so wide screens are filled instead of one long narrow list.
class SpAutoGrid extends StatelessWidget {
  const SpAutoGrid({
    super.key,
    required this.children,
    this.minTile = 420,
    this.maxColumns = 4,
    this.gap = 12,
  });

  final List<Widget> children;
  final double minTile;
  final int maxColumns;
  final double gap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final cols = (c.maxWidth / minTile).floor().clamp(1, maxColumns);
        final w = (c.maxWidth - (cols - 1) * gap) / cols;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final (i, child) in children.indexed)
              SizedBox(width: w, child: SpEntrance(index: i, child: child)),
          ],
        );
      },
    );
  }
}
