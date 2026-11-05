import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
<<<<<<< Updated upstream
=======
import '../../../../core/widgets/sp_language_button.dart';
import '../../../../l10n/generated/app_localizations.dart';
>>>>>>> Stashed changes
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

<<<<<<< Updated upstream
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
=======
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
>>>>>>> Stashed changes

/// `welcome_onboarding` - first screen of the auth module (Stitch screen 01),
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
/// state; the header/ambience/value-prop blocks from v1.0-v1.3 were retired.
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

<<<<<<< Updated upstream
// -----------------------------------------------------------------------------
// Top bar: just the brand logo, centered (mock: leaf mark on light canvas)
// -----------------------------------------------------------------------------
=======
>>>>>>> Stashed changes
class _TopBar extends StatelessWidget {
  const _TopBar({required this.logoAsset});

  final String logoAsset;

  @override
  Widget build(BuildContext context) {
<<<<<<< Updated upstream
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
=======
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool wide = constraints.maxWidth >= 900;
        return Padding(
          padding: EdgeInsets.fromLTRB(
            wide ? 40 : 20,
            wide ? 14 : 8,
            wide ? 40 : 20,
            4,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1080),
              child: SizedBox(
                height: 44,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: SpLanguageButton(),
                    ),
                    Image.asset(
                      logoAsset,
                      height: wide ? 30 : 26,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.eco,
                        size: 24,
                        color: SpColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
>>>>>>> Stashed changes
    );
  }
}

<<<<<<< Updated upstream
// -----------------------------------------------------------------------------
// One carousel page: hero card -> stepper -> headline
// -----------------------------------------------------------------------------
=======
>>>>>>> Stashed changes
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
<<<<<<< Updated upstream
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      child: Column(
        children: [
          _HeroCard(slide: slide),
          const SizedBox(height: 28),
          OnboardingStepper(
            page: page,
            count: _kSlides.length,
            onDotTap: onDotTap,
=======
    final l10n = AppLocalizations.of(context)!;

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        if (constraints.maxWidth < 840) {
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

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(40, 20, 40, 36),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1080),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    flex: 11,
                    child: _HeroCard(slide: slide, wide: true),
                  ),
                  const SizedBox(width: 56),
                  Expanded(
                    flex: 10,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    SpColors.primary,
                                    SpColors.primaryContainer,
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(11),
                              ),
                              child: const Icon(
                                Icons.eco,
                                size: 18,
                                color: SpColors.onPrimary,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              l10n.appName.toUpperCase(),
                              style: SpTypography.labelMd.copyWith(
                                color: SpColors.primary,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 2.4,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        _Headline(
                          slide: slide,
                          align: TextAlign.start,
                          fontSize: 40,
                        ),
                        const SizedBox(height: 14),
                        Text(
                          l10n.welcomeSubtitle,
                          style: SpTypography.bodyLg.copyWith(
                            color: SpColors.onSurfaceVariant,
                            height: 1.55,
                          ),
                        ),
                        const SizedBox(height: 28),
                        OnboardingStepper(
                          page: page,
                          count: 3,
                          onDotTap: onDotTap,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
>>>>>>> Stashed changes
          ),
        );
      },
    );
  }
}

<<<<<<< Updated upstream
// -----------------------------------------------------------------------------
// White hero card: rounded photo + Moisture / Light telemetry strip
// -----------------------------------------------------------------------------
=======
>>>>>>> Stashed changes
class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.slide, this.wide = false});

  final _SlideData slide;
  final bool wide;

  @override
  Widget build(BuildContext context) {
<<<<<<< Updated upstream
    return Container(
      // rounded-3xl white card with a soft brand-tinted elevation.
      padding: const EdgeInsets.all(12),
=======
    final l10n = AppLocalizations.of(context)!;
    final double imageHeight = wide ? 430 : 300;

    return Container(
      padding: EdgeInsets.all(wide ? 14 : 12),
>>>>>>> Stashed changes
      decoration: BoxDecoration(
        color: SpColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(wide ? 30 : 28),
        border: Border.all(color: SpColors.hairline),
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
<<<<<<< Updated upstream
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
=======
            borderRadius: BorderRadius.circular(wide ? 22 : 20),
            child: Stack(
              children: [
                Image.asset(
                  _kMontyAsset,
                  height: imageHeight,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => SizedBox(
                    height: imageHeight,
                    child: const ColoredBox(
                      color: SpColors.surfaceContainerLow,
                    ),
                  ),
                ),
                if (wide) ...[
                  Positioned.fill(
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            stops: const [0.55, 1],
                            colors: [
                              Colors.transparent,
                              Colors.black.withValues(alpha: 0.42),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    start: 16,
                    bottom: 16,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.38),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: SpColors.onPrimary.withValues(alpha: 0.20),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.sensors,
                            size: 14,
                            color: SpColors.onPrimary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            l10n.smartTelemetry,
                            style: SpTypography.labelSm.copyWith(
                              color: SpColors.onPrimary,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
>>>>>>> Stashed changes
            ),
          ),
          const SizedBox(height: 12),
          Container(
<<<<<<< Updated upstream
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
=======
            padding: EdgeInsets.symmetric(
              horizontal: wide ? 16 : 14,
              vertical: wide ? 12 : 10,
            ),
>>>>>>> Stashed changes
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
                if (wide)
                  Container(
                    width: 1,
                    height: 30,
                    margin: const EdgeInsets.symmetric(horizontal: 12),
                    color: SpColors.hairline,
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

<<<<<<< Updated upstream
/// Icon chip + label/value pair - one metric ("Moisture 68% Optimal").
=======
>>>>>>> Stashed changes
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

<<<<<<< Updated upstream
// -----------------------------------------------------------------------------
// Headline: "Enjoy your life with Plants" - accent word in brand green, w900
// -----------------------------------------------------------------------------
=======
>>>>>>> Stashed changes
class _Headline extends StatelessWidget {
  const _Headline({
    required this.slide,
    this.align = TextAlign.center,
    this.fontSize,
  });

  final _SlideData slide;
  final TextAlign align;
  final double? fontSize;

  @override
  Widget build(BuildContext context) {
<<<<<<< Updated upstream
    // 22/30 w800 - sized so the slide-1 headline stays on ONE line like the
    // mock (26 px wrapped on 375 dp devices).
    final base = SpTypography.headlineMd.copyWith(fontWeight: FontWeight.w800);

    return RichText(
      textAlign: TextAlign.center,
=======
    final base = SpTypography.headlineMd.copyWith(
      fontWeight: FontWeight.w800,
      fontSize: fontSize,
      height: fontSize == null ? null : 1.16,
    );

    return RichText(
      textAlign: align,
      textDirection: Directionality.of(context),
>>>>>>> Stashed changes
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

<<<<<<< Updated upstream
// -----------------------------------------------------------------------------
// Primary interactive action hub: Get Started + sign-in footer
// -----------------------------------------------------------------------------
=======
>>>>>>> Stashed changes
class _CtaHub extends StatelessWidget {
  const _CtaHub({required this.onGetStarted, required this.onSignIn});

  final VoidCallback onGetStarted;
  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
<<<<<<< Updated upstream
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
=======
    final l10n = AppLocalizations.of(context)!;

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        if (constraints.maxWidth >= 900) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(40, 10, 40, 24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1080),
                child: Row(
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            l10n.alreadyHaveAccount,
                            style: SpTypography.bodyMd.copyWith(
                              color: SpColors.onSurfaceVariant,
                            ),
                          ),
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
                    ),
                    const SizedBox(width: 32),
                    SizedBox(
                      width: 340,
                      child: _GetStartedButton(
                        onPressed: onGetStarted,
                        label: l10n.getStarted,
                      ),
                    ),
                  ],
                ),
              ),
>>>>>>> Stashed changes
            ),
          );
        }

        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
<<<<<<< Updated upstream
              Text(
                'Already have an account?',
                style:
                    SpTypography.bodyMd.copyWith(color: SpColors.onSurfaceVariant),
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
=======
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
>>>>>>> Stashed changes
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _GetStartedButton extends StatelessWidget {
  const _GetStartedButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
<<<<<<< Updated upstream
    const radius = BorderRadius.all(Radius.circular(28));
=======
    const radius = BorderRadius.all(
      Radius.circular(14),
    );
>>>>>>> Stashed changes

    return DecoratedBox(
      // shadow 0 12px 28px -6px rgba(15,82,56,0.35)
      decoration: const BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: SpColors.ctaShadow,
            offset: Offset(0, 12),
            blurRadius: 28,
            spreadRadius: -6,
          ),
        ],
      ),
      child: Material(
        color: SpColors.primary, // #0F5238 - the mock's dark forest green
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
