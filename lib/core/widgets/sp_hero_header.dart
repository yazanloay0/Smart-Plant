import 'package:flutter/material.dart';

import '../theme/app_typography.dart';
import 'sp_sub_page.dart';

/// One number in a hero header ("3 waiting").
class SpHeroStat {
  const SpHeroStat(this.value, this.label, {this.icon});

  final String value;
  final String label;
  final IconData? icon;
}

/// A rounded colour banner at the top of a page: back button (under the
/// app's top bar), a big icon, title, a line under it, a few numbers and
/// an optional action. Used by the engineers, messages and complaints pages.
class SpHeroHeader extends StatelessWidget {
  const SpHeroHeader({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.stats = const [],
    this.action,
    this.colors = const [Color(0xFF1F4A2B), Color(0xFF2F6B45)],
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final List<SpHeroStat> stats;
  final Widget? action;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    final showBack = SpShellBarScope.of(context);
    return LayoutBuilder(builder: (context, c) {
      final narrow = c.maxWidth < 560;
      final titleBlock = Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: narrow ? 46 : 56,
            height: narrow ? 46 : 56,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
            ),
            child: Icon(icon, color: Colors.white, size: narrow ? 24 : 28),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: (narrow
                          ? SpTypography.headlineLgMobile
                          : SpTypography.headlineLgMobile
                              .copyWith(fontSize: 28))
                      .copyWith(color: Colors.white),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    subtitle!,
                    style: SpTypography.bodyMd.copyWith(
                      color: Colors.white.withValues(alpha: 0.82),
                      height: 1.5,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      );

      return Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: colors,
          ),
          boxShadow: [
            BoxShadow(
              color: colors.first.withValues(alpha: 0.25),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Stack(
          children: [
            // A large faded copy of the icon in the corner.
            PositionedDirectional(
              end: -24,
              bottom: -30,
              child: Icon(
                icon,
                size: 150,
                color: Colors.white.withValues(alpha: 0.06),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                  narrow ? 16 : 24, narrow ? 14 : 20, narrow ? 16 : 24, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (showBack)
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Material(
                          color: Colors.white.withValues(alpha: 0.14),
                          shape: const CircleBorder(),
                          child: IconButton(
                            key: const Key('sub-page-back'),
                            tooltip: MaterialLocalizations.of(context)
                                .backButtonTooltip,
                            onPressed: () => spPopOrHome(context),
                            icon: const Icon(Icons.arrow_back),
                            color: Colors.white,
                            visualDensity: VisualDensity.compact,
                          ),
                        ),
                      ),
                    ),
                  if (narrow || action == null)
                    titleBlock
                  else
                    Row(
                      children: [
                        Expanded(child: titleBlock),
                        const SizedBox(width: 16),
                        action!,
                      ],
                    ),
                  if (stats.isNotEmpty) ...[
                    SizedBox(height: narrow ? 14 : 18),
                    if (narrow)
                      Row(
                        children: [
                          for (final (i, st) in stats.indexed) ...[
                            if (i > 0) const SizedBox(width: 8),
                            Expanded(child: _StatTile(stat: st)),
                          ],
                        ],
                      )
                    else
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [for (final st in stats) _StatPill(stat: st)],
                      ),
                  ],
                  if (narrow && action != null) ...[
                    const SizedBox(height: 16),
                    action!,
                  ],
                ],
              ),
            ),
          ],
        ),
      );
    });
  }
}

/// Phones: value over label, the stats sharing one row.
class _StatTile extends StatelessWidget {
  const _StatTile({required this.stat});

  final SpHeroStat stat;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
      ),
      child: Column(
        children: [
          Text(
            stat.value,
            style: SpTypography.titleMd.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              height: 1.1,
            ),
          ),
          Text(
            stat.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: SpTypography.labelSm.copyWith(
              color: Colors.white.withValues(alpha: 0.85),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({required this.stat});

  final SpHeroStat stat;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (stat.icon != null) ...[
            Icon(stat.icon, size: 16, color: Colors.white),
            const SizedBox(width: 6),
          ],
          Text(
            stat.value,
            style: SpTypography.titleMd.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            stat.label,
            style: SpTypography.labelMd.copyWith(
              color: Colors.white.withValues(alpha: 0.85),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// A light button for the hero's action (white on the colour).
class SpHeroButton extends StatelessWidget {
  const SpHeroButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.color = const Color(0xFF1F4A2B),
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 19, color: color),
              const SizedBox(width: 8),
              Text(
                label,
                style: SpTypography.labelLg.copyWith(
                  color: color,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
