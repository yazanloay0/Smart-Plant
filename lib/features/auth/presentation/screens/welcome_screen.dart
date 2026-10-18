import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../application/onboarding_controller.dart';
import '../widgets/onboarding_stepper.dart';
import '../widgets/plant_showcase_card.dart';
import '../widgets/value_prop_badge.dart';
import '../widgets/welcome_header.dart';

/// Bundled design assets (extracted from the Stitch export renders).
///
/// The original HTML hot-linked `lh3.googleusercontent.com` URLs, but those
/// links are session-bound and expire (they now return HTTP 403), which made
/// the pictures disappear. Local assets load instantly, work offline and
/// never 404. Regenerate with scripts/extract_welcome_assets.py.
const String _kMontyAsset = 'assets/images/monty_deliciosa.jpg';
const String _kLogoAsset = 'assets/images/logo_smart_planet.png';
const String _kAvatarAsset = 'assets/images/avatar_elena.png';

/// Copy for one page of the welcome carousel. Page 1 is the designed screen;
/// pages 2-3 extend the same layout across the care and store story beats.
class _SlideData {
  const _SlideData({
    required this.chipText,
    required this.titleLead,
    required this.titleAccent,
    required this.body,
    required this.moisture,
    required this.light,
  });

  final String chipText;

  /// Headline is split so the accent word renders in brand green (`font-black`).
  final String titleLead;
  final String titleAccent;
  final String body;

  /// Telemetry pill values shown on the showcase card.
  final String moisture;
  final String light;
}

const List<_SlideData> _kSlides = [
  _SlideData(
    chipText: '🌿 Botany meets Intelligence',
    titleLead: 'Enjoy your life with ',
    titleAccent: 'Plants',
    body: 'Connect smart soil sensors, diagnose foliage with Dr. Flora AI, and '
        'curate organic greens tailor-made for your home.',
    moisture: '68% Optimal',
    light: '1,850 Lux',
  ),
  _SlideData(
    chipText: '🌿 Care on autopilot',
    titleLead: 'Never miss a ',
    titleAccent: 'Watering',
    body:
        'Live soil telemetry nudges you before the pot dries out, and the care '
        'journal remembers every leaf Monty has ever grown.',
    moisture: '31% Refill soon',
    light: '920 Lux',
  ),
  _SlideData(
    chipText: '🌿 From greenhouse to doorstep',
    titleLead: 'Fresh greens, ',
    titleAccent: 'Delivered',
    body: 'Browse the Smart Planet store for organic plants and eco supplies, '
        'shipped carbon-neutral straight to your door.',
    moisture: '74% Optimal',
    light: '2,100 Lux',
  ),
];

/// `welcome_onboarding` — first screen of the auth module (Stitch screen 01).
///
/// Fixed shell (header + utility bar + CTA hub) with a swipeable carousel in
/// the middle: hero showcase card, stepper dots, narrative copy and the three
/// value-prop badges. Swipe, dot taps and the CTA all share the
/// [onboardingControllerProvider] state.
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
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            WelcomeHeader(
              title: 'Authentication',
              logoAsset: _kLogoAsset,
              avatarAsset: _kAvatarAsset,
              onBack: () => Navigator.of(context).maybePop(),
            ),
            // Top utility bar: version pill + Skip action (fixed, not swiped).
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: _UtilityBar(onSkip: () => context.go(AppRoutes.home)),
            ),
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
// One carousel page: hero stage → stepper → narrative → value props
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
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(
        children: [
          _HeroStage(slide: slide),
          const SizedBox(height: 24),
          OnboardingStepper(
            page: page,
            count: _kSlides.length,
            onDotTap: onDotTap,
          ),
          const SizedBox(height: 8),
          _NarrativeBlock(slide: slide),
          const SizedBox(height: 24),
          const _ValuePropsRow(),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Hero visual stage: ambient eco aura + potted-plant showcase card
// ─────────────────────────────────────────────────────────────────────────────
class _HeroStage extends StatelessWidget {
  const _HeroStage({required this.slide});

  final _SlideData slide;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Ambient Eco Aura — blur-3xl / blur-2xl circles behind the card.
        _BlurCircle(
          size: 256,
          color: SpColors.secondaryContainer.withOpacity(0.40),
          sigma: 64,
          offset: const Offset(0, -16),
        ),
        _BlurCircle(
          size: 160,
          color: SpColors.primaryFixed.withOpacity(0.30),
          sigma: 40,
          offset: const Offset(48, 32),
        ),
        PlantShowcaseCard(
          plantName: 'Monstera Deliciosa',
          assetPath: _kMontyAsset,
          moistureValue: slide.moisture,
          lightValue: slide.light,
        ),
      ],
    );
  }
}

class _BlurCircle extends StatelessWidget {
  const _BlurCircle({
    required this.size,
    required this.color,
    required this.sigma,
    this.offset = Offset.zero,
  });

  final double size;
  final Color color;
  final double sigma;
  final Offset offset;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Transform.translate(
        offset: offset,
        child: ImageFiltered(
          imageFilter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(shape: BoxShape.circle, color: color),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Narrative & typography block: chip → headline → body copy
// ─────────────────────────────────────────────────────────────────────────────
class _NarrativeBlock extends StatelessWidget {
  const _NarrativeBlock({required this.slide});

  final _SlideData slide;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // "Botany meets Intelligence" chip.
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: SpColors.secondaryContainer.withOpacity(0.70),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            slide.chipText,
            style: SpTypography.labelMd.copyWith(
              color: SpColors.onSecondaryContainer,
            ),
          ),
        ),
        const SizedBox(height: 12),
        // "Enjoy your life with Plants" — accent word in brand green, w900.
        RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            style: SpTypography.headlineLgMobile.copyWith(
              color: SpColors.onSurface,
            ),
            children: [
              TextSpan(text: slide.titleLead),
              TextSpan(
                text: slide.titleAccent,
                style: const TextStyle(
                    fontWeight: FontWeight.w900, color: SpColors.primary),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 384),
          child: Text(
            slide.body,
            textAlign: TextAlign.center,
            style:
                SpTypography.bodyMd.copyWith(color: SpColors.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Value proposition micro-badges (grid-cols-3 gap-2)
// ─────────────────────────────────────────────────────────────────────────────
class _ValuePropsRow extends StatelessWidget {
  const _ValuePropsRow();

  @override
  Widget build(BuildContext context) {
    // IntrinsicHeight gives the Row a finite height (the tallest badge's
    // intrinsic height). Without it, CrossAxisAlignment.stretch inside the
    // unbounded SingleChildScrollView context forces h=Infinity onto the
    // badges and the renderer throws "BoxConstraints forces an infinite
    // height". With it, all three cards still share one equal height.
    return const IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ValuePropBadge(
              icon: Icons.sensors,
              iconBackground: SpColors.badgeSensorBg,
              title: 'IoT Sync',
              subtitle: 'Real-time',
            ),
          ),
          SizedBox(width: 8),
          Expanded(
            child: ValuePropBadge(
              icon: Icons.psychology,
              iconBackground: SpColors.primaryFixed,
              title: 'Dr. Flora AI',
              subtitle: 'Instant scan',
            ),
          ),
          SizedBox(width: 8),
          Expanded(
            child: ValuePropBadge(
              icon: Icons.local_shipping,
              iconBackground: SpColors.tertiaryFixed,
              title: 'Eco Delivery',
              subtitle: 'Carbon neutral',
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Primary interactive action hub
// ─────────────────────────────────────────────────────────────────────────────
class _CtaHub extends StatelessWidget {
  const _CtaHub({required this.onGetStarted, required this.onSignIn});

  final VoidCallback onGetStarted;
  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: SizedBox(
            width: double.infinity,
            child: _GetStartedButton(onPressed: onGetStarted),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'Press to explore green sanctuary',
          style: SpTypography.labelSm.copyWith(color: SpColors.outline),
        ),
        const SizedBox(height: 4),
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
                    color: SpColors.onPrimary.withOpacity(0.20),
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

// ─────────────────────────────────────────────────────────────────────────────
// Top utility bar: pulsing version pill + Skip
// ─────────────────────────────────────────────────────────────────────────────
class _UtilityBar extends StatelessWidget {
  const _UtilityBar({required this.onSkip});

  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: SpColors.surfaceContainerHigh.withOpacity(0.60),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const _PulseDot(),
              const SizedBox(width: 6),
              Text(
                'SMART PLANET V2.4',
                style: SpTypography.labelSm.copyWith(
                  color: SpColors.secondary,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
        TextButton(
          onPressed: onSkip,
          style: TextButton.styleFrom(
            foregroundColor: SpColors.secondary,
            minimumSize: const Size(0, 36),
            padding: const EdgeInsets.symmetric(horizontal: 8),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(
            'Skip',
            style: SpTypography.labelLg.copyWith(color: SpColors.secondary),
          ),
        ),
      ],
    );
  }
}

/// The animate-pulse dot in the version pill.
class _PulseDot extends StatefulWidget {
  const _PulseDot();

  @override
  State<_PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<_PulseDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  late final Animation<double> _opacity = Tween<double>(begin: 1.0, end: 0.35)
      .animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: Container(
        width: 8,
        height: 8,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: SpColors.primary,
        ),
      ),
    );
  }
}
