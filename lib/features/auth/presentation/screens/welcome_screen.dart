import 'dart:math' as math;
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/sp_language_button.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../application/onboarding_controller.dart';
import '../widgets/onboarding_stepper.dart';

// ───────────────────── Palette + tatreez (self-contained) ─────────────────────

/// Palestinian-inspired palette shared by the auth screens:
/// warm limestone paper, tatreez red, flag/olive green and ink black.
class _Pal {
  static const paper = Color(0xFFF7F1E5);
  static const card = Color(0xFFFFFBF2);
  static const stone = Color(0xFFEDE3CF);
  static const ink = Color(0xFF1F1B16);
  static const red = Color(0xFFA8232B);
  static const green = Color(0xFF2F6B3F);
  static const muted = Color(0xFF6B6254);
}

/// Classic 8-point star motif, stitched as little X's like real tatreez.
const List<String> _kStar = [
  '....#....',
  '..#.#.#..',
  '...###...',
  '.#.###.#.',
  '#########',
  '.#.###.#.',
  '...###...',
  '..#.#.#..',
  '....#....',
];

/// A horizontal tatreez strip. Fills the available width and centres the
/// repeating star pattern (symmetrical, so it looks right in LTR and RTL).
class _TatreezBand extends StatelessWidget {
  const _TatreezBand({super.key, this.cell = 3});

  final double cell;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: cell * (_kStar.length + 2),
      width: double.infinity,
      child: CustomPaint(painter: _TatreezPainter(cell)),
    );
  }
}

class _TatreezPainter extends CustomPainter {
  _TatreezPainter(this.cell);

  final double cell;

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

    final rail = Paint()
      ..color = _Pal.ink
      ..strokeWidth = 1;
    canvas.drawLine(const Offset(0, 0.5), Offset(size.width, 0.5), rail);
    canvas.drawLine(
      Offset(0, size.height - 0.5),
      Offset(size.width, size.height - 0.5),
      rail,
    );

    void stitch(double x, double y, Color color) {
      final p = Paint()
        ..color = color
        ..strokeWidth = cell * 0.3
        ..strokeCap = StrokeCap.round;
      final i = cell * 0.12;
      canvas.drawLine(
          Offset(x + i, y + i), Offset(x + cell - i, y + cell - i), p);
      canvas.drawLine(
          Offset(x + cell - i, y + i), Offset(x + i, y + cell - i), p);
    }

    for (var k = 0; k < count; k++) {
      final x0 = startX + k * unit;
      final color = k.isEven ? _Pal.red : _Pal.ink;
      for (var r = 0; r < n; r++) {
        for (var c = 0; c < n; c++) {
          if (_kStar[r][c] == '#') {
            stitch(x0 + c * cell, top + r * cell, color);
          }
        }
      }
      if (k < count - 1) {
        stitch(x0 + (n + 1) * cell, top + 4 * cell, _Pal.green);
      }
    }
  }

  @override
  bool shouldRepaint(_TatreezPainter old) => old.cell != cell;
}

/// Arched top, like the windows and doorways of old Palestinian stone houses.
Path _archPath(Size size) {
  final archH = math.min(size.width * 0.45, size.height * 0.45);
  return Path()
    ..moveTo(0, archH)
    ..arcTo(Rect.fromLTWH(0, 0, size.width, archH * 2), math.pi, math.pi, false)
    ..lineTo(size.width, size.height)
    ..lineTo(0, size.height)
    ..close();
}

class _ArchClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) => _archPath(size);

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

/// Ink outline so the arch stays visible even when the photo has a white sky.
class _ArchBorderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      _archPath(size),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = _Pal.ink,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

const String _kLogoAsset = 'assets/images/logo_smart_planet.png';

/// Existing photo, used as a fallback if a slide photo is missing.
const String _kMontyAsset = 'assets/images/monty_deliciosa.jpg';

/// One photo per slide. Put your 3 photos in assets/images/ with these names
/// (or change the names here). A missing file falls back to the photo above,
/// so the screen never breaks while you add them one by one.
const List<String> _kSlideImages = [
  'assets/images/olive_1.jpg',
  'assets/images/olive_2.jpg',
  'assets/images/olive_3.jpg',
];

class _SlideData {
  const _SlideData({
    required this.image,
    required this.titleLead,
    required this.titleAccent,
  });

  final String image;
  final String titleLead;
  final String titleAccent;
}

List<_SlideData> _buildSlides(AppLocalizations l10n) => [
      _SlideData(
        image: _kSlideImages[0],
        titleLead: l10n.slide1Lead,
        titleAccent: l10n.slide1Accent,
      ),
      _SlideData(
        image: _kSlideImages[1],
        titleLead: l10n.slide2Lead,
        titleAccent: l10n.slide2Accent,
      ),
      _SlideData(
        image: _kSlideImages[2],
        titleLead: l10n.slide3Lead,
        titleAccent: l10n.slide3Accent,
      ),
    ];

// ───────────────────────────── Screen ─────────────────────────────

class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  final PageController _pageController = PageController();
  bool _precached = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_precached) return;
    _precached = true;
    for (final path in [..._kSlideImages, _kMontyAsset]) {
      precacheImage(AssetImage(path), context, onError: (_, __) {});
    }
  }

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
    final l10n = AppLocalizations.of(context)!;
    final slides = _buildSlides(l10n);

    return Scaffold(
      backgroundColor: _Pal.paper,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const _TopBar(),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                // Flutter Web ignores mouse drags on PageView by default;
                // allow them so desktop users can swipe slides too.
                scrollBehavior: const MaterialScrollBehavior().copyWith(
                  dragDevices: {
                    PointerDeviceKind.touch,
                    PointerDeviceKind.mouse,
                    PointerDeviceKind.trackpad,
                  },
                ),
                itemCount: slides.length,
                onPageChanged: (index) => ref
                    .read(onboardingControllerProvider.notifier)
                    .onPageChanged(index),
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

/// The logo is always on the LEFT and the language button on the RIGHT,
/// in both languages, so the bar never changes between English and Arabic.
/// (Physical alignment, not directional.) On phones the logo is centred.
class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 900;
        final logo = Image.asset(
          _kLogoAsset,
          height: wide ? 44 : 36,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) =>
              const Icon(Icons.eco, size: 28, color: _Pal.green),
        );

        return Padding(
          padding: EdgeInsets.fromLTRB(
              wide ? 40 : 20, wide ? 14 : 8, wide ? 40 : 20, 4),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1080),
              child: SizedBox(
                height: 52,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Align(
                      alignment: wide ? Alignment.centerLeft : Alignment.center,
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: wide ? 0 : 72,
                        ),
                        child: Directionality(
                          // The logo artwork is a fixed image: never mirror it.
                          textDirection: TextDirection.ltr,
                          child: logo,
                        ),
                      ),
                    ),
                    Align(
                      alignment: wide
                          ? Alignment.centerRight
                          : AlignmentDirectional.centerStart,
                      child: const SpLanguageButton(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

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
    final l10n = AppLocalizations.of(context)!;

    return LayoutBuilder(
      builder: (context, c) {
        // ── Phone ───────────────────────────────────────────────
        if (c.maxWidth < 840) {
          final imgH = (c.maxHeight - 260).clamp(200.0, 400.0);
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: ConstrainedBox(
              constraints:
                  BoxConstraints(minHeight: math.max(0, c.maxHeight - 24)),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _HeroCard(image: slide.image, imageHeight: imgH),
                  const SizedBox(height: 22),
                  OnboardingStepper(page: page, count: 3, onDotTap: onDotTap),
                  const SizedBox(height: 18),
                  _Headline(slide: slide),
                ],
              ),
            ),
          );
        }

        // ── Web / tablet: photo card + text side by side ────────
        final imgH = (c.maxHeight - 215).clamp(240.0, 430.0);
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
          child: ConstrainedBox(
            constraints:
                BoxConstraints(minHeight: math.max(0, c.maxHeight - 32)),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1080),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      flex: 11,
                      child: _HeroCard(
                        image: slide.image,
                        imageHeight: imgH,
                        wide: true,
                      ),
                    ),
                    const SizedBox(width: 64),
                    Expanded(
                      flex: 10,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(
                            width: 260,
                            child: _TatreezBand(cell: 2.5),
                          ),
                          const SizedBox(height: 18),
                          Text(
                            l10n.appName,
                            style: SpTypography.labelMd.copyWith(
                              color: _Pal.green,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 10),
                          _Headline(
                            slide: slide,
                            align: TextAlign.start,
                            fontSize: 44,
                            reserveTwoLines: false,
                          ),
                          const SizedBox(height: 14),
                          Text(
                            l10n.welcomeSubtitle,
                            style: SpTypography.bodyLg.copyWith(
                              color: _Pal.muted,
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
            ),
          ),
        );
      },
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.image,
    required this.imageHeight,
    this.wide = false,
  });

  final String image;
  final double imageHeight;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final pad = wide ? 18.0 : 14.0;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: _Pal.card,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _Pal.ink, width: 1.5),
      ),
      child: Column(
        children: [
          const _TatreezBand(),
          Padding(
            padding: EdgeInsets.fromLTRB(pad, 12, pad, pad),
            child: SizedBox(
              height: imageHeight,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipPath(
                    clipper: _ArchClipper(),
                    child: ColoredBox(
                      color: _Pal.stone,
                      child: Image.asset(
                        image,
                        fit: BoxFit.cover,
                        gaplessPlayback: true,
                        frameBuilder: (context, child, frame, sync) =>
                            AnimatedOpacity(
                          opacity: (frame == null && !sync) ? 0 : 1,
                          duration: const Duration(milliseconds: 250),
                          child: child,
                        ),
                        // Missing slide photo -> fall back to the old photo.
                        errorBuilder: (_, __, ___) => Image.asset(
                          _kMontyAsset,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              const ColoredBox(color: _Pal.stone),
                        ),
                      ),
                    ),
                  ),
                  IgnorePointer(
                    child: CustomPaint(painter: _ArchBorderPainter()),
                  ),
                ],
              ),
            ),
          ),
          const _TatreezBand(),
        ],
      ),
    );
  }
}

class _Headline extends StatelessWidget {
  const _Headline({
    required this.slide,
    this.align = TextAlign.center,
    this.fontSize,
    this.reserveTwoLines = true,
  });

  final _SlideData slide;
  final TextAlign align;
  final double? fontSize;

  /// On phones the title can wrap, so two lines are reserved to keep the
  /// dots and button from jumping between slides. On wide screens the title
  /// fits on one line, so reserving a second line only leaves a gap.
  final bool reserveTwoLines;

  @override
  Widget build(BuildContext context) {
    final base = SpTypography.headlineMd.copyWith(
      fontWeight: FontWeight.w800,
      fontSize: fontSize,
      height: fontSize == null ? null : 1.2,
    );
    final size = fontSize ?? 24;

    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: reserveTwoLines ? size * 1.3 * 2 : 0,
      ),
      child: RichText(
        textAlign: align,
        textDirection: Directionality.of(context),
        text: TextSpan(
          style: base.copyWith(color: _Pal.ink),
          children: [
            TextSpan(text: slide.titleLead),
            TextSpan(
              text: slide.titleAccent,
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                color: _Pal.red,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SignInRow extends StatelessWidget {
  const _SignInRow({required this.onSignIn});

  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            l10n.alreadyHaveAccount,
            style: SpTypography.bodyMd.copyWith(color: _Pal.muted),
          ),
        ),
        const SizedBox(width: 4),
        TextButton(
          onPressed: onSignIn,
          style: TextButton.styleFrom(
            foregroundColor: _Pal.red,
            minimumSize: const Size(0, 32),
            padding: const EdgeInsets.symmetric(horizontal: 4),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(
            l10n.signIn,
            style: SpTypography.labelLg.copyWith(
              fontWeight: FontWeight.w800,
              color: _Pal.red,
              decoration: TextDecoration.underline,
              decorationColor: _Pal.red,
            ),
          ),
        ),
      ],
    );
  }
}

class _CtaHub extends StatelessWidget {
  const _CtaHub({required this.onGetStarted, required this.onSignIn});

  final VoidCallback onGetStarted;
  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return LayoutBuilder(
      builder: (context, constraints) {
        // ── Web / tablet: sign-in link on one side, button on the other ──
        if (constraints.maxWidth >= 900) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(40, 10, 44, 24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1080),
                child: Row(
                  children: [
                    Expanded(
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: _SignInRow(onSignIn: onSignIn),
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
            ),
          );
        }

        // ── Phone ──
        return Padding(
          // Extra space on the end side leaves room for the hard shadow.
          padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 24, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: double.infinity,
                child: _GetStartedButton(
                  onPressed: onGetStarted,
                  label: l10n.getStarted,
                ),
              ),
              const SizedBox(height: 12),
              _SignInRow(onSignIn: onSignIn),
            ],
          ),
        );
      },
    );
  }
}

/// Flat green button with a hard ink-black offset shadow
/// (no soft blur, which is what makes UIs look generic).
class _GetStartedButton extends StatelessWidget {
  const _GetStartedButton({required this.onPressed, required this.label});

  final VoidCallback onPressed;
  final String label;

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    const radius = BorderRadius.all(Radius.circular(12));

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: _Pal.ink,
            offset: Offset(isRtl ? -4 : 4, 4),
            blurRadius: 0,
          ),
        ],
      ),
      child: Material(
        color: _Pal.green,
        shape: const RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: _Pal.ink, width: 1.5),
        ),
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
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 10),
                // arrow_forward already mirrors itself in RTL
                // (matchTextDirection), so it points "forward" in both
                // languages. Flipping it by hand would flip it twice.
                const Icon(
                  Icons.arrow_forward,
                  size: 20,
                  color: Colors.white,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
