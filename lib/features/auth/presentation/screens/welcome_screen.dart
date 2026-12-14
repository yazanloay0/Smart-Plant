import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/session/session_provider.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/sp_language_button.dart';
import '../../../../core/widgets/sp_tatreez.dart';
import '../../../../l10n/generated/app_localizations.dart';

const String _kLogoAsset = 'assets/images/logo_smart_planet.png';

/// Existing photo, used as a fallback if a slide photo is missing.
const String _kMontyAsset = 'assets/images/monty_deliciosa.jpg';

/// One photo per slide: the old olive tree, a farmer planting an olive tree
/// in Beit Ummar, and the olive harvest in Qaffin. A missing file falls
/// back to the photo above.
const List<String> _kSlideImages = [
  'assets/images/olive_1.jpg',
  'assets/images/welcome_2.jpg',
  'assets/images/welcome_1.jpg',
];

/// How long each slide stays before the next one comes in.
const Duration _kSlideTime = Duration(seconds: 6);

/// Deep olive night used for the shade over the photos.
const Color _kShade = Color(0xFF0D2416);

/// Warm gold for the highlighted word, readable on the dark photo.
const Color _kGold = Color(0xFFF2C46D);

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

String _t(BuildContext context, String en, String ar) =>
    Localizations.localeOf(context).languageCode == 'ar' ? ar : en;

// ───────────────────────────── Screen ─────────────────────────────

/// The first page: a full-screen photo that slowly zooms, drifting aurora
/// light glowing behind frosted-glass panels with the headline, story-style
/// bars that move to the next slide on their own, and floating cards for
/// what the app does.
class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen>
    with TickerProviderStateMixin {
  int _page = 0;
  bool _precached = false;

  /// Fills the current story bar; moves on when full.
  late final AnimationController _progress =
      AnimationController(vsync: this, duration: _kSlideTime)
        ..addStatusListener((s) {
          if (s == AnimationStatus.completed) _go(_page + 1);
        });

  /// Plays the page in once: photo, card, then the rest one after another.
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void initState() {
    super.initState();
    _intro.forward();
    _progress.forward();
  }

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
    _progress.dispose();
    _intro.dispose();
    super.dispose();
  }

  void _go(int index) {
    if (!mounted) return;
    setState(() => _page = index % _kSlideImages.length);
    _progress.forward(from: 0);
  }

  void _onSwipe(DragEndDetails d) {
    final v = d.primaryVelocity ?? 0;
    if (v.abs() < 150) return;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final forward = rtl ? v > 0 : v < 0;
    _go(forward ? _page + 1 : _page + _kSlideImages.length - 1);
  }

  /// Part of the intro, from [start] to [end] (0..1 of its length).
  Animation<double> _part(double start, double end) => CurvedAnimation(
        parent: _intro,
        curve: Interval(start, end, curve: Curves.easeOutCubic),
      );

  @override
  Widget build(BuildContext context) {
    // A remembered sign-in ("Remember me") skips straight to the right page.
    ref.listen<AsyncValue<bool>>(sessionRestoreProvider, (_, next) {
      if (next.valueOrNull != true || !mounted) return;
      context.go(homeRouteFor(ref.read(sessionProvider).role));
    });
    ref.watch(sessionRestoreProvider);

    final l10n = AppLocalizations.of(context)!;
    final slides = _buildSlides(l10n);
    final slide = slides[_page];

    return Scaffold(
      backgroundColor: _kShade,
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onHorizontalDragEnd: _onSwipe,
        child: LayoutBuilder(
          builder: (context, c) {
            final wide = c.maxWidth >= 900;
            return Stack(
              fit: StackFit.expand,
              children: [
                FadeTransition(
                  opacity: _part(0, 0.5),
                  child: _Backdrop(image: slide.image, wide: wide),
                ),
                SafeArea(
                  child: Column(
                    children: [
                      _Reveal(
                        animation: _part(0.15, 0.55),
                        from: const Offset(0, -0.4),
                        child: const _TopBar(),
                      ),
                      Expanded(
                        child: wide
                            ? _WideBody(
                                slide: slide,
                                page: _page,
                                progress: _progress,
                                part: _part,
                                onBar: _go,
                              )
                            : _PhoneBody(
                                slide: slide,
                                page: _page,
                                progress: _progress,
                                part: _part,
                                onBar: _go,
                              ),
                      ),
                    ],
                  ),
                ),
                const Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: IgnorePointer(
                    child: Opacity(
                      opacity: 0.85,
                      child: SpTatreezBand(cell: 2.5),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

// ───────────────────────────── Backdrop ─────────────────────────────

/// The slide photo filling the screen, slowly zooming in, with a soft
/// cross-fade between slides and a dark shade where the text sits.
class _Backdrop extends StatelessWidget {
  const _Backdrop({required this.image, required this.wide});

  final String image;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final stack = Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 900),
            switchInCurve: Curves.easeOut,
            switchOutCurve: Curves.easeIn,
            layoutBuilder: (current, previous) => Stack(
              fit: StackFit.expand,
              children: [...previous, if (current != null) current],
            ),
            child: _KenBurns(key: ValueKey(image), image: image),
          ),
        ),
        // Shade: from the text side (start) on wide screens, from the
        // bottom on phones, plus a light veil under the top bar.
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: wide
                ? LinearGradient(
                    begin: AlignmentDirectional.centerStart,
                    end: AlignmentDirectional.centerEnd,
                    colors: [
                      _kShade.withValues(alpha: 0.92),
                      _kShade.withValues(alpha: 0.55),
                      _kShade.withValues(alpha: 0.15),
                    ],
                    stops: const [0, 0.5, 1],
                  )
                : LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      _kShade.withValues(alpha: 0.45),
                      _kShade.withValues(alpha: 0.05),
                      _kShade.withValues(alpha: 0.75),
                      _kShade.withValues(alpha: 0.97),
                    ],
                    stops: const [0, 0.25, 0.55, 1],
                  ),
          ),
        ),
        // Aurora light fields above the shades: the frosted panels blur
        // them into slow-moving colour — the AI-glass glow.
        const _Aurora(),
      ],
    );
    // Purely decorative: photo, shade and aurora carry no meaning of
    // their own — kept out of the screen-reader walk entirely.
    return ExcludeSemantics(child: stack);
  }
}

/// One drifting light field: a huge, very soft radial gradient whose
/// centre wanders on a slow loop.
class _OrbSpec {
  const _OrbSpec(
    this.color,
    this.alpha,
    this.align,
    this.size,
    this.drift,
    this.phase,
  );

  final Color color;

  /// Peak strength at the orb's centre.
  final double alpha;

  /// Where the orb sits, as a fraction of the screen.
  final Alignment align;

  /// Orb size as a fraction of screen width/height.
  final Size size;

  /// How far the centre wanders, in pixels.
  final Offset drift;

  /// Stagger between orbs (0..1 of the loop).
  final double phase;
}

const List<_OrbSpec> _kAuroraOrbs = [
  _OrbSpec(
    Color(0xFF4CAF6D),
    0.16,
    Alignment(0.55, -0.62),
    Size(0.9, 0.55),
    Offset(46, 30),
    0.00,
  ),
  _OrbSpec(
    Color(0xFFF2C46D),
    0.10,
    Alignment(-0.72, 0.42),
    Size(0.8, 0.5),
    Offset(38, 44),
    0.37,
  ),
  _OrbSpec(
    Color(0xFF7FD8B0),
    0.09,
    Alignment(-0.15, 0.88),
    Size(1.0, 0.46),
    Offset(54, 26),
    0.71,
  ),
];

/// Ambient light drifting behind the frosted panels: the glass blur
/// smears it into slow-moving colour over the photo — the AI-glass glow.
/// Holds perfectly still under reduced motion.
class _Aurora extends StatefulWidget {
  const _Aurora();

  @override
  State<_Aurora> createState() => _AuroraState();
}

class _AuroraState extends State<_Aurora> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 21000),
  );

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (!MediaQuery.disableAnimationsOf(context)) _c.repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Widget _orb(_OrbSpec o, Offset drift) {
    return Align(
      alignment: o.align,
      child: FractionallySizedBox(
        widthFactor: o.size.width,
        heightFactor: o.size.height,
        child: Transform.translate(
          offset: drift,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                colors: [
                  o.color.withValues(alpha: o.alpha),
                  o.color.withValues(alpha: 0),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final moving = _c.isAnimating;
            final t = _c.value * 2 * math.pi;
            return Stack(
              fit: StackFit.expand,
              children: [
                for (final o in _kAuroraOrbs)
                  _orb(
                    o,
                    !moving
                        ? Offset.zero
                        : Offset(
                            o.drift.dx * math.sin(t + o.phase * 2 * math.pi),
                            o.drift.dy * math.cos(t + o.phase * 2 * math.pi),
                          ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// A photo that keeps zooming in slowly while it is shown.
class _KenBurns extends StatelessWidget {
  const _KenBurns({super.key, required this.image});

  final String image;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 1.0, end: 1.12),
      duration: _kSlideTime + const Duration(seconds: 2),
      curve: Curves.easeOut,
      builder: (context, s, child) => Transform.scale(scale: s, child: child),
      child: Image.asset(
        image,
        fit: BoxFit.cover,
        gaplessPlayback: true,
        errorBuilder: (_, __, ___) => Image.asset(
          _kMontyAsset,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const ColoredBox(color: _kShade),
        ),
      ),
    );
  }
}

// ───────────────────────────── Top bar ─────────────────────────────

/// The logo on a frosted pill on the left and the language button on the
/// right, in both languages. On phones the logo is centred.
class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 900;
        // The logo grows with the screen: bigger on large monitors, still
        // clear on small phones.
        final logoHeight = wide
            ? (constraints.maxWidth * 0.045).clamp(42.0, 66.0)
            : (constraints.maxWidth * 0.11).clamp(36.0, 50.0);
        final vPad = wide ? 10.0 : 8.0;
        final logo = _Glass(
          radius: 22,
          opacity: 0.9,
          padding: EdgeInsets.symmetric(
            horizontal: wide ? 20 : 14,
            vertical: vPad,
          ),
          child: Directionality(
            // The logo artwork is a fixed image: never mirror it.
            textDirection: TextDirection.ltr,
            child: Image.asset(
              _kLogoAsset,
              height: logoHeight,
              fit: BoxFit.contain,
              semanticLabel: l10n.appName,
              errorBuilder: (_, __, ___) =>
                  const Icon(Icons.eco, size: 26, color: SpPal.green),
            ),
          ),
        );

        return Padding(
          padding: EdgeInsets.fromLTRB(
              wide ? 40 : 16, wide ? 18 : 10, wide ? 40 : 16, 4),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1180),
              child: SizedBox(
                height: logoHeight + vPad * 2,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Align(
                      alignment: wide ? Alignment.centerLeft : Alignment.center,
                      child: logo,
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

// ───────────────────────────── Layouts ─────────────────────────────

typedef _Part = Animation<double> Function(double start, double end);

class _WideBody extends StatelessWidget {
  const _WideBody({
    required this.slide,
    required this.page,
    required this.progress,
    required this.part,
    required this.onBar,
  });

  final _SlideData slide;
  final int page;
  final Animation<double> progress;
  final _Part part;
  final ValueChanged<int> onBar;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(40, 8, 40, 40),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child: Row(
            children: [
              Expanded(
                flex: 11,
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: _Reveal(
                      animation: part(0.25, 0.75),
                      from: const Offset(0, 0.12),
                      child: _Glass(
                        radius: 28,
                        dark: true,
                        iridescent: true,
                        specular: true,
                        padding: const EdgeInsets.fromLTRB(36, 32, 36, 30),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _Reveal(
                              animation: part(0.4, 0.8),
                              child: _AppChip(label: l10n.appName),
                            ),
                            const SizedBox(height: 20),
                            _Headline(slide: slide, fontSize: 46),
                            const SizedBox(height: 14),
                            _Reveal(
                              animation: part(0.5, 0.9),
                              child: Text(
                                l10n.welcomeSubtitle,
                                style: SpTypography.bodyLg.copyWith(
                                  color: Colors.white.withValues(alpha: 0.78),
                                  height: 1.55,
                                ),
                              ),
                            ),
                            const SizedBox(height: 22),
                            _Reveal(
                              animation: part(0.52, 0.9),
                              child: const _GoldRule(),
                            ),
                            const SizedBox(height: 16),
                            _Reveal(
                              animation: part(0.55, 0.95),
                              child: _StoryBars(
                                page: page,
                                progress: progress,
                                onTap: onBar,
                              ),
                            ),
                            const SizedBox(height: 26),
                            _Reveal(
                              animation: part(0.6, 1),
                              child: const _Actions(row: true),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 40),
              Expanded(
                flex: 7,
                child: _Reveal(
                  animation: part(0.5, 1),
                  from: const Offset(0.15, 0),
                  child: const _FeatureCloud(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PhoneBody extends StatelessWidget {
  const _PhoneBody({
    required this.slide,
    required this.page,
    required this.progress,
    required this.part,
    required this.onBar,
  });

  final _SlideData slide;
  final int page;
  final Animation<double> progress;
  final _Part part;
  final ValueChanged<int> onBar;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return LayoutBuilder(
      builder: (context, c) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 26),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: math.max(0, c.maxHeight - 26)),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Reveal(
                animation: part(0.35, 0.8),
                child: const _FeatureStrip(),
              ),
              const SizedBox(height: 22),
              _Reveal(
                animation: part(0.4, 0.85),
                child: _Glass(
                  dark: true,
                  radius: 26,
                  iridescent: true,
                  specular: true,
                  opacity: 0.34,
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _AppChip(label: l10n.appName),
                      const SizedBox(height: 14),
                      _Headline(
                        slide: slide,
                        fontSize: 32,
                        reserveTwoLines: true,
                      ),
                      const SizedBox(height: 10),
                      _Reveal(
                        animation: part(0.5, 0.9),
                        child: Text(
                          l10n.welcomeSubtitle,
                          style: SpTypography.bodyLg.copyWith(
                            color: Colors.white.withValues(alpha: 0.8),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      _Reveal(
                        animation: part(0.52, 0.9),
                        child: const _GoldRule(),
                      ),
                      const SizedBox(height: 14),
                      _Reveal(
                        animation: part(0.55, 0.95),
                        child: _StoryBars(
                          page: page,
                          progress: progress,
                          onTap: onBar,
                        ),
                      ),
                      const SizedBox(height: 22),
                      _Reveal(
                        animation: part(0.6, 1),
                        child: const _Actions(row: false),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ───────────────────────────── Pieces ─────────────────────────────

/// Fades and slides [child] in with [animation].
class _Reveal extends StatelessWidget {
  const _Reveal({
    required this.animation,
    required this.child,
    this.from = const Offset(0, 0.25),
  });

  final Animation<double> animation;
  final Widget child;
  final Offset from;

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween(begin: from, end: Offset.zero).animate(animation),
        child: child,
      ),
    );
  }
}

/// Frosted glass: blurs and re-saturates what is behind it, catches light on
/// its top and bottom edges, and floats on a soft shadow so panels read as
/// real glass over the photo.
class _Glass extends StatelessWidget {
  const _Glass({
    required this.child,
    this.radius = 20,
    this.padding = const EdgeInsets.all(16),
    this.dark = false,
    this.opacity,
    this.iridescent = false,
    this.specular = false,
  });

  final Widget child;
  final double radius;
  final EdgeInsets padding;
  final bool dark;
  final double? opacity;

  /// Rim light mixing warm gold and cool mint into the hairline edge,
  /// for the hero panels.
  final bool iridescent;

  /// A slow band of light gliding across the panel, like light catching
  /// real glass.
  final bool specular;

  // 1.25x saturation (luminance matrix lerped toward it) so the photo behind
  // keeps its colour through the blur instead of greying out.
  static const List<double> _kSaturate = <double>[
    0.01575, 0.894, 0.09025, 0, 0, //
    0.26575, 0.644, 0.09025, 0, 0, //
    0.26575, 0.894, -0.15975, 0, 0, //
    0, 0, 0, 1, 0,
  ];

  static final ui.ImageFilter _kGlassFilter = ui.ImageFilter.compose(
    outer: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
    inner: const ui.ColorFilter.matrix(_kSaturate),
  );

  /// Light falls from the top and rims the bottom edge.
  static const LinearGradient _kSheen = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0x38FFFFFF),
      Color(0x0AFFFFFF),
      Color(0x05FFFFFF),
      Color(0x1FFFFFFF),
    ],
    stops: [0.0, 0.4, 0.78, 1.0],
  );

  /// The hairline edge: brightest at the top, dim along the bottom rim.
  static const LinearGradient _kEdge = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0x59FFFFFF),
      Color(0x1CFFFFFF),
      Color(0x12FFFFFF),
      Color(0x2EFFFFFF),
    ],
    stops: [0.0, 0.42, 0.72, 1.0],
  );

  /// Hero rim: gold and mint woven into the white hairline, so the edge
  /// reads as lit glass rather than a flat outline.
  static const SweepGradient _kIridescent = SweepGradient(
    colors: [
      Color(0x73FFFFFF),
      Color(0x66F2C46D),
      Color(0x4D9FE0B8),
      Color(0x59FFFFFF),
      Color(0x47F2C46D),
      Color(0x73FFFFFF),
    ],
    stops: [0.0, 0.22, 0.45, 0.68, 0.86, 1.0],
    transform: GradientRotation(-0.9),
  );

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(radius);
    final innerR = BorderRadius.circular(math.max(0, radius - 1));
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: r,
        gradient: iridescent ? _kIridescent : _kEdge,
        boxShadow: const [
          BoxShadow(
            color: Color(0x30000000),
            blurRadius: 22,
            offset: Offset(0, 10),
          ),
        ],
      ),
      // The 1 dp gradient ring shows around the blurred panel as its edge.
      child: Padding(
        padding: const EdgeInsets.all(1),
        child: ClipRRect(
          borderRadius: innerR,
          child: BackdropFilter(
            filter: _kGlassFilter,
            child: Container(
              padding: padding,
              decoration: BoxDecoration(
                borderRadius: innerR,
                color: dark
                    ? _kShade.withValues(alpha: opacity ?? 0.38)
                    : Colors.white.withValues(alpha: opacity ?? 0.16),
                gradient: _kSheen,
              ),
              child: specular
                  ? Stack(
                      children: [
                        child,
                        const Positioned.fill(
                          child: IgnorePointer(child: _SpecularSweep()),
                        ),
                      ],
                    )
                  : child,
            ),
          ),
        ),
      ),
    );
  }
}

/// A soft band of light gliding across a glass panel every few seconds,
/// as if light were catching real glass. Stays off under reduced motion.
class _SpecularSweep extends StatefulWidget {
  const _SpecularSweep();

  @override
  State<_SpecularSweep> createState() => _SpecularSweepState();
}

class _SpecularSweepState extends State<_SpecularSweep>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 9000),
  );

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (!MediaQuery.disableAnimationsOf(context)) _c.repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        // The band crosses in the first part of each cycle, then rests.
        final t = (_c.value * 2.6).clamp(0.0, 1.0);
        return FractionallySizedBox(
          widthFactor: 0.6,
          alignment: Alignment(-1.8 + t * 3.6, 0),
          child: Transform(
            transform: Matrix4.skewX(-0.3),
            child: const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0x00FFFFFF),
                    Color(0x12FFFFFF),
                    Color(0x00FFFFFF),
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

/// "Smart Planet" with a softly pulsing live dot.
class _AppChip extends StatelessWidget {
  const _AppChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
        gradient: _Glass._kSheen,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Decorative: the chip's text label already speaks.
          const ExcludeSemantics(
            child: _Breathing(
              child: Icon(Icons.eco, size: 16, color: _kGold),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: SpTypography.labelMd.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}

/// A short gold hairline that fades out toward the end: the brand accent
/// separating the pitch from the controls.
class _GoldRule extends StatelessWidget {
  const _GoldRule();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 3,
      width: 56,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(2),
        gradient: LinearGradient(
          begin: AlignmentDirectional.centerStart,
          end: AlignmentDirectional.centerEnd,
          colors: [
            _kGold,
            _kGold.withValues(alpha: 0.45),
            _kGold.withValues(alpha: 0),
          ],
        ),
      ),
    );
  }
}

/// The slide title; each new title rises in, word by word feel, with
/// the highlighted word in gold.
class _Headline extends StatelessWidget {
  const _Headline({
    required this.slide,
    required this.fontSize,
    this.reserveTwoLines = false,
  });

  final _SlideData slide;
  final double fontSize;

  /// Keeps two lines of room on phones so the bars and buttons below do
  /// not jump between slides.
  final bool reserveTwoLines;

  @override
  Widget build(BuildContext context) {
    // The OS bold-text setting bumps the headline to the heaviest cut.
    final base = SpTypography.headlineMd.copyWith(
      fontWeight:
          MediaQuery.boldTextOf(context) ? FontWeight.w900 : FontWeight.w800,
      fontSize: fontSize,
      height: 1.2,
      color: Colors.white,
    );
    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: reserveTwoLines ? fontSize * 1.2 * 2 : 0,
      ),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 650),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        layoutBuilder: (current, previous) => Stack(
          alignment: AlignmentDirectional.topStart,
          children: [...previous, if (current != null) current],
        ),
        transitionBuilder: (child, a) => FadeTransition(
          opacity: a,
          child: SlideTransition(
            position: Tween(
              begin: const Offset(0, 0.35),
              end: Offset.zero,
            ).animate(a),
            child: child,
          ),
        ),
        child: RichText(
          key: ValueKey(slide.titleLead),
          textDirection: Directionality.of(context),
          text: TextSpan(
            style: base,
            children: [
              TextSpan(text: slide.titleLead),
              TextSpan(
                text: slide.titleAccent,
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  color: _kGold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One bar per slide, like stories: past ones full, the current one
/// filling up, the next ones empty. Tap a bar to jump to it.
class _StoryBars extends StatelessWidget {
  const _StoryBars({
    required this.page,
    required this.progress,
    required this.onTap,
  });

  final int page;
  final Animation<double> progress;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < _kSlideImages.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: Semantics(
              button: true,
              label:
                  _t(context, 'Story ${i + 1} of 3', 'القصة ${i + 1} من 3'),
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onTap(i),
                  child: Padding(
                    // 20 dp above and below the 5 dp bar: a 45 dp target.
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: SizedBox(
                        height: 5,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            ColoredBox(
                              color: Colors.white.withValues(alpha: 0.26),
                            ),
                            AnimatedBuilder(
                              animation: progress,
                              builder: (context, _) => FractionallySizedBox(
                                alignment: AlignmentDirectional.centerStart,
                                widthFactor: i < page
                                    ? 1
                                    : i == page
                                        ? progress.value
                                        : 0,
                                child: const ColoredBox(color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// "Get started" and "Sign in": side by side on wide screens, stacked on
/// phones.
class _Actions extends StatelessWidget {
  const _Actions({required this.row});

  final bool row;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Straight into the app; an account is asked for only when needed.
    final start = _ShineButton(
      label: l10n.getStarted,
      onTap: () => context.go(AppRoutes.home),
    );
    final signIn = _GhostButton(
      label: l10n.signIn,
      onTap: () => context.push(AppRoutes.signIn),
    );
    if (row) {
      return Row(
        children: [
          Expanded(flex: 3, child: start),
          const SizedBox(width: 12),
          Expanded(flex: 2, child: signIn),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [start, const SizedBox(height: 10), signIn],
    );
  }
}

/// Green button with a light sweep passing over it every few seconds;
/// lifts and pushes its arrow forward under the mouse.
class _ShineButton extends StatefulWidget {
  const _ShineButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  State<_ShineButton> createState() => _ShineButtonState();
}

class _ShineButtonState extends State<_ShineButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shine = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3200),
  );
  bool _hover = false;
  bool _down = false;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (!MediaQuery.disableAnimationsOf(context)) _shine.repeat();
  }

  @override
  void dispose() {
    _shine.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const r = BorderRadius.all(Radius.circular(16));
    final button = MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() {
        _hover = false;
        _down = false;
      }),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _down = true),
        onTapCancel: () => setState(() => _down = false),
        onTapUp: (_) => setState(() => _down = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _down ? 0.96 : (_hover ? 1.02 : 1),
          duration: Duration(milliseconds: _down ? 90 : 380),
          curve: _down ? Curves.easeOut : Curves.easeOutBack,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            height: 56,
            decoration: BoxDecoration(
              borderRadius: r,
              gradient: const LinearGradient(
                colors: [SpPal.green, Color(0xFF3F8A55)],
              ),
              boxShadow: [
                BoxShadow(
                  color: SpPal.green.withValues(alpha: _hover ? 0.6 : 0.4),
                  blurRadius: _hover ? 26 : 16,
                  offset: Offset(0, _hover ? 10 : 6),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: r,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // The sweep: a soft white band crossing in the first
                  // third of each cycle, then resting.
                  AnimatedBuilder(
                    animation: _shine,
                    builder: (context, _) {
                      final t = (_shine.value * 3).clamp(0.0, 1.0);
                      return FractionallySizedBox(
                        widthFactor: 0.35,
                        alignment: Alignment(-1.8 + t * 3.6, 0),
                        child: Transform(
                          transform: Matrix4.skewX(-0.35),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.white.withValues(alpha: 0),
                                  Colors.white.withValues(alpha: 0.28),
                                  Colors.white.withValues(alpha: 0),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        widget.label,
                        style: SpTypography.labelLg.copyWith(
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      AnimatedPadding(
                        duration: const Duration(milliseconds: 260),
                        curve: Curves.easeOutBack,
                        padding: EdgeInsetsDirectional.only(
                          start: _hover ? 16 : 10,
                        ),
                        // arrow_forward mirrors itself in Arabic.
                        child: const Icon(
                          Icons.arrow_forward,
                          size: 20,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    // One announced node: the label speaks once with a button role; the
    // arrow glyph is decorative.
    return Semantics(
      button: true,
      label: widget.label,
      child: ExcludeSemantics(child: button),
    );
  }
}

/// See-through outlined button that fills in under the mouse and presses
/// down like the primary one.
class _GhostButton extends StatefulWidget {
  const _GhostButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  State<_GhostButton> createState() => _GhostButtonState();
}

class _GhostButtonState extends State<_GhostButton> {
  bool _hover = false;
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final button = MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() {
        _hover = false;
        _down = false;
      }),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _down = true),
        onTapCancel: () => setState(() => _down = false),
        onTapUp: (_) => setState(() => _down = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _down ? 0.96 : (_hover ? 1.02 : 1),
          duration: Duration(milliseconds: _down ? 90 : 380),
          curve: _down ? Curves.easeOut : Curves.easeOutBack,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            height: 56,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: Colors.white.withValues(alpha: _hover ? 0.95 : 0.1),
              border: Border.all(
                color: Colors.white.withValues(alpha: _hover ? 1 : 0.45),
                width: 1.4,
              ),
            ),
            child: AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 220),
              style: SpTypography.labelLg.copyWith(
                fontWeight: FontWeight.w800,
                color: _hover ? SpPal.green : Colors.white,
              ),
              child: Text(widget.label),
            ),
          ),
        ),
      ),
    );
    // Same announced node as the primary button: the label speaks once
    // with a button role.
    return Semantics(
      button: true,
      label: widget.label,
      child: ExcludeSemantics(child: button),
    );
  }
}

class _Feature {
  const _Feature(this.icon, this.en, this.ar, this.enSub, this.arSub);

  final IconData icon;
  final String en;
  final String ar;
  final String enSub;
  final String arSub;
}

const List<_Feature> _kFeatures = [
  _Feature(Icons.document_scanner_outlined, 'Plant doctor', 'طبيب النباتات',
      'Snap a photo, get the cure', 'صوّر نبتتك واعرف علاجها'),
  _Feature(Icons.water_drop_outlined, 'Watering reminders', 'تذكير بالري',
      'Never miss a day', 'لن تنسى موعداً بعد اليوم'),
  _Feature(Icons.local_shipping_outlined, 'Delivered home', 'توصيل للبيت',
      'From the nursery to your door', 'من المشتل إلى بابك'),
];

/// Wide screens: three frosted cards floating gently at different paces.
class _FeatureCloud extends StatelessWidget {
  const _FeatureCloud();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var i = 0; i < _kFeatures.length; i++)
          Padding(
            padding: EdgeInsetsDirectional.only(
              bottom: 18,
              end: i.isOdd ? 48 : 0,
            ),
            child: _Floating(
              phase: i * 0.33,
              child: _FeatureCard(feature: _kFeatures[i]),
            ),
          ),
      ],
    );
  }
}

class _FeatureCard extends StatefulWidget {
  const _FeatureCard({required this.feature});

  final _Feature feature;

  @override
  State<_FeatureCard> createState() => _FeatureCardState();
}

class _FeatureCardState extends State<_FeatureCard> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final f = widget.feature;
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedScale(
        scale: _hover ? 1.05 : 1,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutBack,
        child: SizedBox(
          width: 280,
          child: _Glass(
            radius: 20,
            iridescent: true,
            opacity: _hover ? 0.26 : 0.16,
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: _hover ? _kGold : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: AnimatedRotation(
                    turns: _hover ? -0.05 : 0,
                    duration: const Duration(milliseconds: 300),
                    // Decorative: the title beside it already speaks.
                    child: ExcludeSemantics(
                      child: Icon(f.icon, color: SpPal.green, size: 24),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _t(context, f.en, f.ar),
                        style: SpTypography.labelLg.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _t(context, f.enSub, f.arSub),
                        style: SpTypography.labelSm.copyWith(
                          color: Colors.white.withValues(alpha: 0.75),
                        ),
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
  }
}

/// Phones: the same three as small frosted chips.
class _FeatureStrip extends StatelessWidget {
  const _FeatureStrip();

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (var i = 0; i < _kFeatures.length; i++)
          _Floating(
            phase: i * 0.33,
            distance: 3,
            child: _Glass(
              radius: 999,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Decorative: the chip label beside it already speaks.
                  ExcludeSemantics(
                    child: Icon(_kFeatures[i].icon, size: 15, color: _kGold),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _t(context, _kFeatures[i].en, _kFeatures[i].ar),
                    style: SpTypography.labelSm.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Bobs [child] up and down forever; [phase] (0..1) staggers neighbours.
class _Floating extends StatefulWidget {
  const _Floating({
    required this.child,
    this.phase = 0,
    this.distance = 8,
  });

  final Widget child;
  final double phase;
  final double distance;

  @override
  State<_Floating> createState() => _FloatingState();
}

class _FloatingState extends State<_Floating>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 4200),
  );

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (!MediaQuery.disableAnimationsOf(context)) _c.repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return RepaintBoundary(child: widget.child);
    }
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        final y =
            math.sin((_c.value + widget.phase) * 2 * math.pi) * widget.distance;
        return Transform.translate(offset: Offset(0, y), child: child);
      },
      child: RepaintBoundary(child: widget.child),
    );
  }
}

/// Slowly grows and shrinks, like breathing.
class _Breathing extends StatefulWidget {
  const _Breathing({required this.child});

  final Widget child;

  @override
  State<_Breathing> createState() => _BreathingState();
}

class _BreathingState extends State<_Breathing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (!MediaQuery.disableAnimationsOf(context)) _c.repeat(reverse: true);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;
    return ScaleTransition(
      scale: Tween(begin: 0.85, end: 1.15).animate(
        CurvedAnimation(parent: _c, curve: Curves.easeInOut),
      ),
      child: widget.child,
    );
  }
}
