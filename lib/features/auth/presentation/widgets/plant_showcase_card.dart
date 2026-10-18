import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';

/// Hero showcase card from the welcome design: the potted Monstera
/// ("Monty") on a white organic-depth card, with a species badge on top and
/// the live sensor telemetry pill at the bottom.
class PlantShowcaseCard extends StatelessWidget {
  const PlantShowcaseCard({
    super.key,
    required this.plantName,
    required this.assetPath,
    required this.moistureValue,
    required this.lightValue,
    this.moistureLabel = 'Moisture',
    this.lightLabel = 'Light',
    this.width = 320,
  });

  final String plantName;

  /// Bundle-relative asset path, e.g. `assets/images/monty_deliciosa.jpg`.
  final String assetPath;
  final String moistureValue;
  final String lightValue;
  final String moistureLabel;
  final String lightLabel;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      // aspect-[4/5], rounded-[32px], bg-surface-container-lowest,
      // shadow 0 20px 48px -12px rgba(15,82,56,0.12)
      decoration: BoxDecoration(
        color: SpColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(32),
        boxShadow: const [
          BoxShadow(
            color: SpColors.cardShadow,
            offset: Offset(0, 20),
            blurRadius: 48,
            spreadRadius: -12,
          ),
        ],
      ),
      child: AspectRatio(
        aspectRatio: 4 / 5,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _TopRow(plantName: plantName),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Center(child: _PlantImage(assetPath: assetPath)),
                ),
              ),
              _TelemetryPill(
                moistureLabel: moistureLabel,
                moistureValue: moistureValue,
                lightLabel: lightLabel,
                lightValue: lightValue,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopRow extends StatelessWidget {
  const _TopRow({required this.plantName});

  final String plantName;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: SpColors.surfaceContainer,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.eco, size: 15, color: SpColors.primary),
              const SizedBox(width: 6),
              Text(
                plantName,
                style: SpTypography.labelSm
                    .copyWith(color: SpColors.onSurfaceVariant),
              ),
            ],
          ),
        ),
        Container(
          width: 32,
          height: 32,
          decoration: const BoxDecoration(
            color: SpColors.surfaceContainerLow,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: SpColors.headerShadow,
                offset: Offset(0, 1),
                blurRadius: 2,
              ),
            ],
          ),
          child: const Icon(Icons.auto_awesome, size: 18, color: SpColors.primary),
        ),
      ],
    );
  }
}

class _PlantImage extends StatelessWidget {
  const _PlantImage({required this.assetPath});

  final String assetPath;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      assetPath,
      fit: BoxFit.contain,
      // fade-in once the frame is ready (works for assets too)
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (wasSynchronouslyLoaded) return child;
        return AnimatedOpacity(
          opacity: frame == null ? 0 : 1,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
          child: child,
        );
      },
      errorBuilder: (_, __, ___) => Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.local_florist, size: 96, color: SpColors.primaryFixed),
          const SizedBox(height: 8),
          Text('Monty', style: SpTypography.labelMd.copyWith(color: SpColors.outline)),
        ],
      ),
    );
  }
}

class _TelemetryPill extends StatelessWidget {
  const _TelemetryPill({
    required this.moistureLabel,
    required this.moistureValue,
    required this.lightLabel,
    required this.lightValue,
  });

  final String moistureLabel;
  final String moistureValue;
  final String lightLabel;
  final String lightValue;

  @override
  Widget build(BuildContext context) {
    return Container(
      // rounded-2xl, bg-surface-container-low/90, p-2.5
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: SpColors.surfaceContainerLow.withValues(alpha: 0.90),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: _TelemetryCell(
              icon: Icons.water_drop,
              label: moistureLabel,
              value: moistureValue,
            ),
          ),
          Container(
            width: 1,
            height: 24,
            color: SpColors.outlineVariant.withValues(alpha: 0.50),
          ),
          Expanded(
            child: _TelemetryCell(
              icon: Icons.wb_sunny,
              label: lightLabel,
              value: lightValue,
            ),
          ),
        ],
      ),
    );
  }
}

class _TelemetryCell extends StatelessWidget {
  const _TelemetryCell({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 18, color: SpColors.primary),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label, style: SpTypography.labelSm.copyWith(color: SpColors.outline)),
            Text(
              value,
              style: SpTypography.labelMd.copyWith(
                color: SpColors.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
