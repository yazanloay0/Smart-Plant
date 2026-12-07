import 'package:flutter/material.dart';

import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/sp_motion.dart';
import '../../../../core/widgets/sp_tatreez.dart';

const String _kLogoAsset = 'assets/images/logo_smart_planet.png';

/// The photo side of the sign-in and sign-up pages: a photo from Palestine
/// under a green shade, the logo, a welcome line and what the app gives.
/// [compact] is the short strip at the top on phones.
class AuthBrandPanel extends StatelessWidget {
  const AuthBrandPanel({
    super.key,
    this.compact = false,
    this.photo = 'assets/images/welcome_1.jpg',
    this.titleEn = 'Welcome back',
    this.titleAr = 'مرحباً بعودتك',
    this.lineEn = 'Your plants, your land and your garden, in one place.',
    this.lineAr = 'نباتاتك وأرضك وحديقتك في مكان واحد.',
    this.features,
  });

  /// The short strip on phones.
  final bool compact;
  final String photo;
  final String titleEn;
  final String titleAr;
  final String lineEn;
  final String lineAr;

  /// What the page offers, as (icon, English, Arabic); by default what the
  /// app gives a customer.
  final List<(IconData, String, String)>? features;

  @override
  Widget build(BuildContext context) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    String t(String en, String a) => ar ? a : en;
    final features =
        this.features?.map((f) => (f.$1, t(f.$2, f.$3))).toList() ??
            [
              (
                Icons.document_scanner_outlined,
                t('A smart plant doctor: snap a leaf',
                    'طبيب نباتات ذكي: صوّر الورقة'),
              ),
              (
                Icons.support_agent_outlined,
                t('Agronomists who answer for free',
                    'مهندسون زراعيون يجيبون عن أسئلتك مجاناً'),
              ),
              (
                Icons.storefront_outlined,
                t('Supplies from Palestinian companies',
                    'مستلزمات من شركات ومشاتل فلسطينية'),
              ),
            ];
    return Stack(
      fit: StackFit.expand,
      children: [
        // The photo keeps zooming in slowly while the page is open.
        RepaintBoundary(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 1, end: 1.12),
            duration: const Duration(seconds: 14),
            curve: Curves.easeOut,
            builder: (context, s, child) =>
                Transform.scale(scale: s, child: child),
            child: Image.asset(photo, fit: BoxFit.cover),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: compact
                  ? const [Color(0x6624543A), Color(0xE624543A)]
                  : const [Color(0x9924543A), Color(0xF224543A)],
            ),
          ),
        ),
        Align(
          alignment: compact ? Alignment.bottomCenter : Alignment.center,
          child: Padding(
            padding: compact
                ? const EdgeInsets.fromLTRB(20, 0, 20, 46)
                : const EdgeInsets.all(48),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: compact
                    ? CrossAxisAlignment.center
                    : CrossAxisAlignment.start,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Image.asset(_kLogoAsset,
                        height: compact ? 34 : 44, fit: BoxFit.contain),
                  ),
                  if (!compact) ...[
                    const SizedBox(height: 26),
                    Text(
                      t(titleEn, titleAr),
                      style: SpTypography.headlineLgMobile.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 34,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      t(lineEn, lineAr),
                      style: SpTypography.bodyLg.copyWith(
                        color: Colors.white.withValues(alpha: 0.9),
                        height: 1.6,
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: 220,
                      child: SpTatreezBand(
                        cell: 2.5,
                        tint: Colors.white.withValues(alpha: 0.5),
                      ),
                    ),
                    const SizedBox(height: 22),
                    for (final (i, (icon, text)) in features.indexed)
                      SpEntrance(
                        index: i + 2,
                        step: const Duration(milliseconds: 120),
                        maxDelay: const Duration(milliseconds: 600),
                        from: const Offset(0.12, 0),
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.25)),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 42,
                                  height: 42,
                                  decoration: BoxDecoration(
                                    color: SpPal.amber,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(icon, color: SpPal.ink, size: 22),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    text,
                                    style: SpTypography.labelLg.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
