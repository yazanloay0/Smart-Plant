import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';

/// Fixed top bar of every auth-module "stack" screen: back button, brand
/// logo, screen title, profile avatar — mirrors the Stitch shell header.
class WelcomeHeader extends StatelessWidget {
  const WelcomeHeader({
    super.key,
    required this.title,
    required this.logoAsset,
    required this.avatarAsset,
    this.onBack,
  });

  final String title;

  /// Bundle-relative asset paths (see assets/images/).
  final String logoAsset;
  final String avatarAsset;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: SpColors.surface,
        boxShadow: [
          BoxShadow(
            color: SpColors.headerShadow,
            offset: Offset(0, 1),
            blurRadius: 8,
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 64,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                _BackButton(onTap: onBack),
                const SizedBox(width: 8),
                Image.asset(
                  logoAsset,
                  height: 28,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const SizedBox(
                    height: 28,
                    child: Icon(Icons.eco, color: SpColors.primary, size: 24),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: SpTypography.titleMd.copyWith(color: SpColors.onSurface),
                ),
                const Spacer(),
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: SpColors.primaryContainer.withValues(alpha: 0.20),
                      width: 2,
                    ),
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      avatarAsset,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          const ColoredBox(color: SpColors.surfaceVariant),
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

class _BackButton extends StatelessWidget {
  const _BackButton({this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap ?? () => Navigator.of(context).maybePop(),
        child: const SizedBox(
          width: 44,
          height: 44,
          child: Icon(
            Icons.arrow_back_ios_new,
            size: 24,
            color: SpColors.onSurface,
          ),
        ),
      ),
    );
  }
}
