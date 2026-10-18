import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../application/onboarding_controller.dart';
import '../widgets/onboarding_stepper.dart';

/// Bundled design asset (see assets/images/ and the README's asset section).
///
/// The original HTML hot-linked `lh3.googleusercontent.com` URLs, but those
/// links are session-bound and expire (they now return HTTP 403), which made
/// the pictures disappear. Local assets load instantly, work offline and
/// never 404.
const String _kMontyAsset = 'assets/images/monty_deliciosa.jpg';
const String _kLogoAsset = 'assets/images/logo_smart_planet.png';

/// Copy for one page of the welcome carousel. Page 1 is the designed screen;
/// pages 2-3 extend the same layout across the care and store story beats.
class _SlideData {
  const _SlideData({
    required this.titleLead,
    required this.titleAccent,
    required this.moisture,
    required this.light,
  });

  /// Headline is split so the accent word renders in brand green (`font-black`).
  final String titleLead;
  final String titleAccent;

  /// Telemetry values shown under the hero photo.
  final String moisture;
  final String light;
}

const List<_SlideData> _kSlides = [
  _SlideData(
    titleLead: 'Enjoy your life with ',
    titleAccent: 'Plants',
    moisture: '68% Optimal',
    light: '1,850 Lux',
  ),
  _SlideData(
    titleLead: 'Never miss a ',
    titleAccent: 'Watering',
    moisture: '31% Refill soon',
    light: '920 Lux',
  ),
  _SlideData(
    titleLead: 'Fresh greens, ',
    titleAccent: 'Delivered',
    moisture: '74% Optimal',
    light: '2,100 Lux',
  ),
];

/// `welcome_onboarding` — first screen of the auth module (Stitch screen 01),
/// simplified in v1.5 to the minimal Figma layout:
///
///   logo (top, centered)        -> _TopBar
///   white hero card: photo +    -> _HeroCard (ClipRRect photo + telemetry
///   Moisture / Light cells         strip, one _TelemetryCell per metric)
///   carousel dots               -> OnboardingStepper
///   "Enjoy your life with X"    -> _Headline (RichText, accent in primary)
///   Get Started (dark pill)     -> _GetStartedButton
///   "Already have an account?   -> _CtaHub footer row
///    Sign In"
///
/// Swipe, dot taps and the CTA all share the [onboardingControllerProvider]
/// state; the header/ambience/value-prop blocks from v1.0–v1.3 were retired.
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

  /// Provider changes are the single animation trigger: dot taps and CTA
  /// presses mutate state here; the listener below animates the PageView.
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
    ref.listen<OnboardingState>(onboardingControllerProvider, (previous, next) {
      final currentPage =
          _pageController.hasClients ? _pageController.page?.round() : null;
      if (currentPage != null && currentPage != next.page) {
        _pageController.animateToPage(
          next.page,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic,
        );
      }
    });

    final page = ref.watch(onboardingControllerProvider).page;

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
                itemCount: _kSlides.length,
                onPageChanged: (index) => ref
                    .read(onboardingControllerProvider.notifier)
                    .onPageChanged(index),
                itemBuilder: (context, index) => _SlideContent(
                  slide: _kSlides[index],
                  page: page,
                  onDotTap: _onDotTap,
                ),
              ),
            ),
            // Primary interactive action hub (fixed above the safe area).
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

// ─────────────────────────────────────────────────────────────────────────────
// Top bar: just the brand logo, centered (mock: leaf mark on light canvas)
// ─────────────────────────────────────────────────────────────────────────────
class _TopBar extends StatelessWidget {
  const _TopBar({required this.logoAsset});

  final String logoAsset;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
      child: SizedBox(
        height: 44,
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
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// One carousel page: hero card → stepper → headline
// ─────────────────────────────────────────────────────────────────────────────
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
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight:
                constraints.maxHeight > 40 ? constraints.maxHeight - 40 : 0,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _HeroCard(slide: slide),
                  const SizedBox(height: 28),
                  OnboardingStepper(
                    page: page,
                    count: _kSlides.length,
                    onDotTap: onDotTap,
                  ),
                  const SizedBox(height: 28),
                  _Headline(slide: slide),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// White hero card: rounded photo + Moisture / Light telemetry strip
// ─────────────────────────────────────────────────────────────────────────────
class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.slide});

  final _SlideData slide;

  @override
  Widget build(BuildContext context) {
    return Container(
      // rounded-3xl white card with a soft brand-tinted elevation.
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
                child: ColoredBox(color: SpColors.surfaceContainerLow),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: SpColors.surface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _TelemetryCell(
                    icon: Icons.water_drop,
                    label: 'Moisture',
                    value: slide.moisture,
                  ),
                ),
                Expanded(
                  child: _TelemetryCell(
                    icon: Icons.wb_sunny,
                    label: 'Light',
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

/// Icon chip + label/value pair — one metric ("Moisture 68% Optimal").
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
          child: Icon(icon, size: 18, color: SpColors.primary),
        ),
        const SizedBox(width: 10),
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: SpTypography.labelSm.copyWith(color: SpColors.outline),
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
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Headline: "Enjoy your life with Plants" — accent word in brand green, w900
// ─────────────────────────────────────────────────────────────────────────────
class _Headline extends StatelessWidget {
  const _Headline({required this.slide});

  final _SlideData slide;

  @override
  Widget build(BuildContext context) {
    // 22/30 w800 — sized so the slide-1 headline stays on ONE line like the
    // mock (26 px wrapped on 375 dp devices).
    final base = SpTypography.headlineMd.copyWith(fontWeight: FontWeight.w800);

    return RichText(
      textAlign: TextAlign.center,
      text: TextSpan(
        style: base.copyWith(color: SpColors.onSurface),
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

// ─────────────────────────────────────────────────────────────────────────────
// Primary interactive action hub: Get Started + sign-in footer
// ─────────────────────────────────────────────────────────────────────────────
class _CtaHub extends StatelessWidget {
  const _CtaHub({required this.onGetStarted, required this.onSignIn});

  final VoidCallback onGetStarted;
  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: SizedBox(
              width: double.infinity,
              child: _GetStartedButton(onPressed: onGetStarted),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Already have an account?',
                style: SpTypography.bodyMd
                    .copyWith(color: SpColors.onSurfaceVariant),
              ),
              const SizedBox(width: 4),
              TextButton(
                onPressed: onSignIn,
                style: TextButton.styleFrom(
                  foregroundColor: SpColors.primary,
                  minimumSize: const Size(0, 32),
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  'Sign In',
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

class _GetStartedButton extends StatelessWidget {
  const _GetStartedButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.all(Radius.circular(28));

    return DecoratedBox(
      // shadow 0 12px 28px -6px rgba(15,82,56,0.35)
      decoration: BoxDecoration(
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
        color: SpColors.primary, // #0F5238 — the mock's dark forest green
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
                  'Get Started',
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
                    color: SpColors.onPrimary.withValues(alpha: 0.20),
                  ),
                  child: const Icon(
                    Icons.arrow_forward,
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
