import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../application/onboarding_controller.dart';
import '../widgets/onboarding_stepper.dart';

const String _kMontyAsset = 'assets/images/monty_deliciosa.jpg';
const String _kLogoAsset = 'assets/images/logo_smart_planet.png';

class _SlideData {
  const _SlideData({
    required this.titleLead,
    required this.titleAccent,
    required this.moisture,
    required this.light,
  });

  final String titleLead;
  final String titleAccent;
  final String moisture;
  final String light;
}

// Localized onboarding slides.
List<_SlideData> _buildSlides(AppLocalizations l10n) {
  return [
    _SlideData(
      titleLead: l10n.slide1Lead,
      titleAccent: l10n.slide1Accent,
      moisture: l10n.slide1Moisture,
      light: l10n.slide1Light,
    ),
    _SlideData(
      titleLead: l10n.slide2Lead,
      titleAccent: l10n.slide2Accent,
      moisture: l10n.slide2Moisture,
      light: l10n.slide2Light,
    ),
    _SlideData(
      titleLead: l10n.slide3Lead,
      titleAccent: l10n.slide3Accent,
      moisture: l10n.slide3Moisture,
      light: l10n.slide3Light,
    ),
  ];
}

class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  final PageController _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onDotTap(int index) {
    ref.read(onboardingControllerProvider.notifier).onPageChanged(index);
  }

  void _onCtaPressed() {
    final state = ref.read(onboardingControllerProvider);

    if (state.isLastPage) {
      context.push(AppRoutes.signUp);
    } else {
      ref.read(onboardingControllerProvider.notifier).nextPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<OnboardingState>(
      onboardingControllerProvider,
      (previous, next) {
        final currentPage =
            _pageController.hasClients ? _pageController.page?.round() : null;

        if (currentPage != null && currentPage != next.page) {
          _pageController.animateToPage(
            next.page,
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutCubic,
          );
        }
      },
    );

    final page = ref.watch(onboardingControllerProvider).page;
    final l10n = AppLocalizations.of(context)!;
    final slides = _buildSlides(l10n);

    return Scaffold(
      backgroundColor: SpColors.surface,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const _TopBar(logoAsset: _kLogoAsset),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: slides.length,
                onPageChanged: (index) {
                  ref
                      .read(onboardingControllerProvider.notifier)
                      .onPageChanged(index);
                },
                itemBuilder: (context, index) => _SlideContent(
                  slide: slides[index],
                  page: page,
                  onDotTap: _onDotTap,
                ),
              ),
            ),
            SafeArea(
              top: false,
              child: _CtaHub(
                onGetStarted: _onCtaPressed,
                onSignIn: () => context.push(AppRoutes.signIn),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Top bar: language selector + centered logo
// -----------------------------------------------------------------------------

class _TopBar extends ConsumerWidget {
  const _TopBar({required this.logoAsset});

  final String logoAsset;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final locale = ref.watch(localeProvider);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
      child: SizedBox(
        height: 44,
        child: Row(
          children: [
            PopupMenuButton<String>(
              tooltip: l10n.changeLanguage,
              onSelected: (code) {
                ref.read(localeProvider.notifier).changeLocale(code);
              },
              itemBuilder: (context) => [
                PopupMenuItem<String>(
                  value: 'ar',
                  child: Row(
                    children: [
                      const Text('🇵🇸'),
                      const SizedBox(width: 10),
                      Text(l10n.arabic),
                    ],
                  ),
                ),
                PopupMenuItem<String>(
                  value: 'en',
                  child: Row(
                    children: [
                      const Text('🇬🇧'),
                      const SizedBox(width: 10),
                      Text(l10n.english),
                    ],
                  ),
                ),
              ],
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: SpColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: SpColors.outline),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.language,
                      size: 17,
                      color: SpColors.primary,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      locale.languageCode == 'ar' ? 'AR' : 'EN',
                      style: SpTypography.labelSm.copyWith(
                        color: SpColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Icon(
                      Icons.keyboard_arrow_down,
                      size: 16,
                      color: SpColors.primary,
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: Center(
                child: Image.asset(
                  logoAsset,
                  height: 26,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.eco,
                    size: 24,
                    color: SpColors.primary,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 76),
          ],
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// One carousel page: hero card -> stepper -> headline
// -----------------------------------------------------------------------------

class _SlideContent extends StatelessWidget {
  const _SlideContent({
    required this.slide,
    required this.page,
    required this.onDotTap,
  });

  final _SlideData slide;
  final int page;
  final ValueChanged<int> onDotTap;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      child: Column(
        children: [
          _HeroCard(slide: slide),
          const SizedBox(height: 28),
          OnboardingStepper(
            page: page,
            count: 3,
            onDotTap: onDotTap,
          ),
          const SizedBox(height: 28),
          _Headline(slide: slide),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// White hero card: photo + Moisture / Light telemetry
// -----------------------------------------------------------------------------

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.slide});

  final _SlideData slide;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: SpColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: SpColors.cardShadow,
            offset: Offset(0, 8),
            blurRadius: 24,
            spreadRadius: -8,
          ),
        ],
      ),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Image.asset(
              _kMontyAsset,
              height: 300,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const SizedBox(
                height: 300,
                child: ColoredBox(
                  color: SpColors.surfaceContainerLow,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 10,
            ),
            decoration: BoxDecoration(
              color: SpColors.surface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _TelemetryCell(
                    icon: Icons.water_drop,
                    label: l10n.moisture,
                    value: slide.moisture,
                  ),
                ),
                Expanded(
                  child: _TelemetryCell(
                    icon: Icons.wb_sunny,
                    label: l10n.light,
                    value: slide.light,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Telemetry cell
// -----------------------------------------------------------------------------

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
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: SpColors.surfaceContainerLowest,
          ),
          child: Icon(
            icon,
            size: 18,
            color: SpColors.primary,
          ),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: SpTypography.labelSm.copyWith(
                  color: SpColors.outline,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: SpTypography.labelLg.copyWith(
                  fontWeight: FontWeight.w700,
                  color: SpColors.onSurface,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// Headline: localized text with green accent
// -----------------------------------------------------------------------------

class _Headline extends StatelessWidget {
  const _Headline({required this.slide});

  final _SlideData slide;

  @override
  Widget build(BuildContext context) {
    final base = SpTypography.headlineMd.copyWith(
      fontWeight: FontWeight.w800,
    );

    return RichText(
      textAlign: TextAlign.center,
      textDirection: Directionality.of(context),
      text: TextSpan(
        style: base.copyWith(
          color: SpColors.onSurface,
        ),
        children: [
          TextSpan(text: slide.titleLead),
          TextSpan(
            text: slide.titleAccent,
            style: const TextStyle(
              fontWeight: FontWeight.w900,
              color: SpColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Primary actions: Get Started + Sign In
// -----------------------------------------------------------------------------

class _CtaHub extends StatelessWidget {
  const _CtaHub({
    required this.onGetStarted,
    required this.onSignIn,
  });

  final VoidCallback onGetStarted;
  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 400,
            ),
            child: SizedBox(
              width: double.infinity,
              child: _GetStartedButton(
                onPressed: onGetStarted,
                label: l10n.getStarted,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  l10n.alreadyHaveAccount,
                  style: SpTypography.bodyMd.copyWith(
                    color: SpColors.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              TextButton(
                onPressed: onSignIn,
                style: TextButton.styleFrom(
                  foregroundColor: SpColors.primary,
                  minimumSize: const Size(0, 32),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                  ),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  l10n.signIn,
                  style: SpTypography.labelLg.copyWith(
                    fontWeight: FontWeight.w700,
                    color: SpColors.primary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Get Started button
// -----------------------------------------------------------------------------

class _GetStartedButton extends StatelessWidget {
  const _GetStartedButton({
    required this.onPressed,
    required this.label,
  });

  final VoidCallback onPressed;
  final String label;

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.all(
      Radius.circular(28),
    );

    return DecoratedBox(
      decoration: const BoxDecoration(
        borderRadius: radius,
        boxShadow: const [
          BoxShadow(
            color: SpColors.ctaShadow,
            offset: Offset(0, 12),
            blurRadius: 28,
            spreadRadius: -6,
          ),
        ],
      ),
      child: Material(
        color: SpColors.primary,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: onPressed,
          child: SizedBox(
            height: 56,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: SpTypography.labelLg.copyWith(
                    fontWeight: FontWeight.w700,
                    color: SpColors.onPrimary,
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: SpColors.onPrimary.withValues(
                      alpha: 0.20,
                    ),
                  ),
                  child: Icon(
                    Directionality.of(context) == TextDirection.rtl
                        ? Icons.arrow_back
                        : Icons.arrow_forward,
                    size: 20,
                    color: SpColors.onPrimary,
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
