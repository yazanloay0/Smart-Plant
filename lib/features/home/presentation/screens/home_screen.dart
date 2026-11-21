import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/sp_language_button.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../application/home_controller.dart';

// ───────────────────── Palette + tatreez (self-contained) ─────────────────────

/// Palestinian-inspired palette: warm limestone paper, tatreez red,
/// flag/olive green and ink black.
class _Pal {
  static const paper = Color(0xFFF7F1E5);
  static const card = Color(0xFFFFFBF2);
  static const stone = Color(0xFFEDE3CF);
  static const ink = Color(0xFF1F1B16);
  static const red = Color(0xFFA8232B);
  static const green = Color(0xFF2F6B3F);
  static const muted = Color(0xFF6B6254);
  static const amber = Color(0xFFB7791F);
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

class _TatreezBand extends StatelessWidget {
  const _TatreezBand({this.cell = 3});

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

// ───────────────────────────── Helpers ─────────────────────────────

const String _kLogoAsset = 'assets/images/logo_smart_planet.png';

/// Must match `HomeShellScreen._webBreakpoint`: from this width up the shell
/// shows a sidebar that already carries the logo.
const double _kShellSidebarBreakpoint = 800;
const String _kAvatarAsset = 'assets/images/avatar_elena.png';

/// The floating bottom nav is 106 dp tall; the scroll view flows behind it,
/// so the last section needs clearance (phones only - the web sidebar has no
/// bottom bar).
const double _kNavClearance = 130;

bool _isAr(BuildContext context) =>
    Localizations.localeOf(context).languageCode == 'ar';

BoxDecoration _cardDeco({Color color = _Pal.card, double radius = 10}) {
  return BoxDecoration(
    color: color,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: _Pal.ink, width: 1.5),
  );
}

/// Hard offset shadow (no blur), flipped in RTL.
List<BoxShadow> _hardShadow(bool rtl, [double d = 4]) => [
      BoxShadow(
        color: _Pal.ink,
        offset: Offset(rtl ? -d : d, d),
        blurRadius: 0,
      ),
    ];

void _snack(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: _Pal.ink,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        content: Text(
          text,
          style: SpTypography.bodyMd.copyWith(color: Colors.white),
        ),
      ),
    );
}

/// Arabic counts for the two labels that are built inside the controller.
String _arTasksDue(int n) {
  if (n == 0) return 'لا مهام اليوم';
  if (n == 1) return 'مهمة واحدة';
  if (n == 2) return 'مهمتان';
  if (n <= 10) return '$n مهام';
  return '$n مهمة';
}

String _arRemaining(int n) => n == 0 ? 'اكتملت كلها' : 'المتبقي $n';

/// The task texts come from the controller in English; translate the common
/// ones here until they move into the ARB files.
String _trTime(bool ar, String s) =>
    ar ? s.replaceAll('AM', 'ص').replaceAll('PM', 'م') : s;

String _trDetail(bool ar, String s) {
  if (!ar) return s;
  return s
      .replaceAll('Organic Fertilizer', 'سماد عضوي')
      .replaceAll('Water', 'ري')
      .replaceAllMapped(RegExp(r'(\d+)\s*ml'), (m) => '${m[1]} مل');
}

// ───────────────────────────── Screen ─────────────────────────────

/// Home tab. State lives in [homeControllerProvider]; this widget only
/// reflects it. Works on phones (bottom nav) and on the web (sidebar):
/// content is capped to 960 dp and uses two columns when there is room.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({
    super.key,
    this.onOpenAiDoctor,
    this.onOpenStore,
    this.onOpenProfile,
  });

  /// Called by "Scan My Plant" (the shell flips to the AI Doctor tab).
  final VoidCallback? onOpenAiDoctor;

  final VoidCallback? onOpenStore;

  final VoidCallback? onOpenProfile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final HomeState state = ref.watch(homeControllerProvider);
    final HomeController controller = ref.read(homeControllerProvider.notifier);
    final l10n = AppLocalizations.of(context)!;
    final ar = _isAr(context);

    final int remaining = state.tasks.where((t) => !t.isDone).length;
    final String tasksDue = ar ? _arTasksDue(remaining) : state.tasksDueLabel;
    final String remainingLabel =
        ar ? _arRemaining(remaining) : state.remainingLabel;

    return LayoutBuilder(
      builder: (context, c) {
        final double bottom = c.maxWidth >= 1100 ? 40 : _kNavClearance;

        return ColoredBox(
          color: _Pal.paper,
          child: SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              padding: EdgeInsets.only(bottom: bottom),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 960),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Padding(
                        padding: EdgeInsets.fromLTRB(20, 8, 20, 0),
                        child: _TatreezBand(cell: 2.5),
                      ),
                      _HomeHeader(
                        cartItemCount: state.cartItemCount,
                        onOpenCart: onOpenStore,
                        onOpenProfile: onOpenProfile,
                      ),
                      _GreetingBlock(
                        tasksDueLabel: tasksDue,
                        plantCount: state.plantCount,
                      ),
                      const _TelemetrySnapshot(),
                      const SizedBox(height: 16),
                      _PlantCareSection(
                        tasks: state.tasks,
                        remainingLabel: remainingLabel,
                        onToggle: controller.toggleTaskDone,
                      ),
                      _DoctorTeaser(
                        onScan: onOpenAiDoctor,
                        onHelp: () => _snack(
                          context,
                          l10n.moduleComingSoon(l10n.aiDiagnosisGuide),
                        ),
                      ),
                      _RecommendedSection(
                        plants: state.plants,
                        isWishlisted: state.isWishlisted,
                        onToggleWishlist: controller.toggleWishlist,
                        onAddToCart: (RecommendedPlant plant) {
                          controller.addToCart(plant.id);
                          _snack(context, l10n.plantAddedToCart(plant.name));
                        },
                        onSeeAll: onOpenStore ??
                            () => _snack(
                                  context,
                                  l10n.moduleComingSoon(l10n.store),
                                ),
                      ),
                      _BottomCards(
                        onExplore: () => _snack(
                          context,
                          l10n.moduleComingSoon(l10n.gardenServices),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// ───────────────────────────── Header ─────────────────────────────

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({
    required this.cartItemCount,
    this.onOpenCart,
    this.onOpenProfile,
  });

  final int cartItemCount;
  final VoidCallback? onOpenCart;
  final VoidCallback? onOpenProfile;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return LayoutBuilder(
      builder: (context, constraints) {
        final bool showBell = constraints.maxWidth >= 420;
        // On wide screens the shell sidebar already shows the brand, so the
        // header logo is hidden to avoid showing it twice.
        final bool showLogo =
            MediaQuery.sizeOf(context).width < _kShellSidebarBreakpoint;
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 12, 12),
          // Physical LTR so the logo stays on the left in both languages,
          // exactly like the welcome screen.
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              children: [
                // Same logo as welcome / sign-in / sign-up. LTR so it never mirrors.
                if (showLogo)
                  Image.asset(
                    key: const Key('header-logo'),
                    _kLogoAsset,
                    height: 38,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) =>
                        const Icon(Icons.eco, size: 30, color: _Pal.green),
                  ),
                const Spacer(),
                const SpLanguageButton(),
                if (showBell)
                  _HeaderIconButton(
                    key: const Key('header-bell'),
                    icon: Icons.notifications_outlined,
                    semanticLabel: l10n.notifications,
                    showDot: true,
                    onPressed: () => _snack(
                      context,
                      l10n.moduleComingSoon(l10n.notifications),
                    ),
                  ),
                _HeaderIconButton(
                  key: const Key('header-cart'),
                  icon: Icons.shopping_bag_outlined,
                  semanticLabel: l10n.shoppingCart,
                  badgeLabel: '$cartItemCount',
                  onPressed: onOpenCart ??
                      () => _snack(context, l10n.moduleComingSoon(l10n.store)),
                ),
                const SizedBox(width: 4),
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: InkWell(
                    key: const Key('header-avatar'),
                    onTap: onOpenProfile ??
                        () => _snack(
                              context,
                              l10n.moduleComingSoon(l10n.profile),
                            ),
                    customBorder: const CircleBorder(),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: _Pal.ink, width: 1.5),
                      ),
                      child: ClipOval(
                        child: Image.asset(
                          _kAvatarAsset,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const ColoredBox(
                            color: _Pal.stone,
                            child: Icon(
                              Icons.person,
                              size: 18,
                              color: _Pal.green,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// 44 dp header button with an optional presence dot (bell) or count badge
/// (bag). Corners use directional positions so they mirror in RTL.
class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.showDot = false,
    this.badgeLabel,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback onPressed;
  final bool showDot;
  final String? badgeLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: InkWell(
        onTap: onPressed,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 44,
          height: 44,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(icon, size: 22, color: _Pal.ink),
              if (showDot)
                PositionedDirectional(
                  top: 10,
                  end: 11,
                  child: Container(
                    width: 9,
                    height: 9,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _Pal.red,
                      border: Border.all(color: _Pal.paper, width: 1.5),
                    ),
                  ),
                ),
              if (badgeLabel != null)
                PositionedDirectional(
                  top: 6,
                  end: 6,
                  child: Container(
                    width: 17,
                    height: 17,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _Pal.red,
                      border: Border.all(color: _Pal.paper, width: 1.5),
                    ),
                    child: Text(
                      badgeLabel!,
                      style: SpTypography.labelSm.copyWith(
                        color: Colors.white,
                        fontSize: 10,
                        height: 1,
                        fontWeight: FontWeight.w700,
                      ),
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

// ───────────────────────────── Greeting ─────────────────────────────

class _GreetingBlock extends StatelessWidget {
  const _GreetingBlock({
    required this.tasksDueLabel,
    required this.plantCount,
  });

  final String tasksDueLabel;
  final int plantCount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  l10n.goodMorningElena,
                  maxLines: 2,
                  style: SpTypography.headlineLgMobile.copyWith(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    color: _Pal.ink,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              _Chip(label: tasksDueLabel, showDot: true),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            l10n.plantsHappyToday(plantCount),
            style: SpTypography.bodyMd.copyWith(color: _Pal.muted, height: 1.5),
          ),
        ],
      ),
    );
  }
}

/// Small stone label with an ink outline.
class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    this.showDot = false,
    this.icon,
    this.color = _Pal.green,
  });

  final String label;
  final bool showDot;
  final IconData? icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: _Pal.stone,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: _Pal.ink, width: 1.2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 6),
          ],
          if (showDot) ...[
            Container(
              width: 7,
              height: 7,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: _Pal.red,
              ),
            ),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: SpTypography.labelMd.copyWith(
                color: _Pal.ink,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ───────────────────────────── Telemetry ─────────────────────────────

class _TelemetrySnapshot extends StatelessWidget {
  const _TelemetrySnapshot();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: _StatCard(
              icon: Icons.water_drop,
              iconColor: _Pal.green,
              label: l10n.moisture,
              value: '64%',
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _StatCard(
              icon: Icons.wb_sunny,
              iconColor: _Pal.amber,
              label: l10n.exposure,
              value: l10n.optimal,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _StatCard(
              icon: Icons.thermostat,
              iconColor: _Pal.red,
              label: l10n.roomTemp,
              value: '22°C',
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
      decoration: _cardDeco(),
      child: Column(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _Pal.stone,
              border: Border.all(color: _Pal.ink, width: 1.2),
            ),
            child: Icon(icon, size: 17, color: iconColor),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: SpTypography.labelSm.copyWith(color: _Pal.muted),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: SpTypography.bodyLg.copyWith(
              fontSize: 16,
              height: 1.2,
              fontWeight: FontWeight.w800,
              color: _Pal.ink,
            ),
          ),
        ],
      ),
    );
  }
}

// ───────────────────────────── Section header ─────────────────────────────

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    this.leadingIcon,
    this.trailingLabel,
  });

  final String title;
  final IconData? leadingIcon;
  final String? trailingLabel;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (leadingIcon != null) ...[
          Icon(leadingIcon, size: 20, color: _Pal.red),
          const SizedBox(width: 8),
        ],
        Expanded(
          child: Text(
            title,
            style: SpTypography.titleMd.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: _Pal.ink,
            ),
          ),
        ),
        if (trailingLabel != null) _Chip(label: trailingLabel!),
      ],
    );
  }
}

// ───────────────────────────── Plant care ─────────────────────────────

class _PlantCareSection extends StatelessWidget {
  const _PlantCareSection({
    required this.tasks,
    required this.remainingLabel,
    required this.onToggle,
  });

  final List<CareTask> tasks;
  final String remainingLabel;
  final void Function(String taskId) onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SectionHeader(
            leadingIcon: Icons.checklist,
            title: l10n.todaysPlantCare,
            trailingLabel: remainingLabel,
          ),
          const SizedBox(height: 12),
          // Two columns when there is room (web), one on phones.
          LayoutBuilder(
            builder: (context, c) {
              final bool twoCols = c.maxWidth >= 620;
              final double w = twoCols ? (c.maxWidth - 12) / 2 : c.maxWidth;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final t in tasks)
                    SizedBox(
                      width: w,
                      child: _CareTaskCard(task: t, onToggle: onToggle),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _CareTaskCard extends StatelessWidget {
  const _CareTaskCard({required this.task, required this.onToggle});

  final CareTask task;
  final void Function(String taskId) onToggle;

  @override
  Widget build(BuildContext context) {
    final ar = _isAr(context);
    final bool isWater = task.kind == CareTaskKind.water;
    final Color detailColor = isWater ? _Pal.green : _Pal.muted;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: _cardDeco(),
      child: Row(
        children: [
          _PlantPhotoBox(imageAsset: task.imageAsset),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.plantName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SpTypography.labelLg.copyWith(
                    fontWeight: FontWeight.w800,
                    color: task.isDone ? _Pal.muted : _Pal.ink,
                    decoration: task.isDone
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
                  ),
                ),
                const SizedBox(height: 4),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: _TaskChip(kind: task.kind),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Icon(
                      isWater ? Icons.water_drop : Icons.compost,
                      size: 15,
                      color: detailColor,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        _trDetail(ar, task.detailLabel),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: SpTypography.bodyMd.copyWith(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: detailColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    const Icon(Icons.schedule, size: 13, color: _Pal.muted),
                    const SizedBox(width: 4),
                    Text(
                      _trTime(ar, task.scheduledLabel),
                      style: SpTypography.labelSm.copyWith(color: _Pal.muted),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          _DoneToggle(
            taskId: task.id,
            done: task.isDone,
            onTap: () => onToggle(task.id),
          ),
        ],
      ),
    );
  }
}

/// Status label on a care card: green "Needs Water" or red "Fertilize".
class _TaskChip extends StatelessWidget {
  const _TaskChip({required this.kind});

  final CareTaskKind kind;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final bool isWater = kind == CareTaskKind.water;
    final Color c = isWater ? _Pal.green : _Pal.red;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: _Pal.stone,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: c, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(shape: BoxShape.circle, color: c),
          ),
          const SizedBox(width: 5),
          Text(
            isWater ? l10n.needsWater : l10n.fertilize,
            style: SpTypography.labelSm
                .copyWith(color: c, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

/// Round check button. Rest: card fill with a green tick. Done: solid green.
class _DoneToggle extends StatelessWidget {
  const _DoneToggle({
    required this.taskId,
    required this.done,
    required this.onTap,
  });

  final String taskId;
  final bool done;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Semantics(
      button: true,
      label: done ? l10n.taskCompleted : l10n.markTaskDone,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: done ? _Pal.green : _Pal.card,
          border: Border.all(color: _Pal.ink, width: 1.5),
        ),
        child: Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          child: InkWell(
            key: Key('care-done-$taskId'),
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: Icon(
              Icons.check,
              size: 22,
              color: done ? Colors.white : _Pal.green,
            ),
          ),
        ),
      ),
    );
  }
}

class _PlantPhotoBox extends StatelessWidget {
  const _PlantPhotoBox({required this.imageAsset});

  final String imageAsset;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _Pal.ink, width: 1.2),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(7),
        child: Image.asset(
          imageAsset,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const ColoredBox(
            color: _Pal.stone,
            child: Icon(Icons.eco_outlined, size: 22, color: _Pal.muted),
          ),
        ),
      ),
    );
  }
}

// ───────────────────────────── AI doctor teaser ─────────────────────────────

/// Double frame (ink + thin red), like an embroidered panel.
class _DoctorTeaser extends StatelessWidget {
  const _DoctorTeaser({required this.onScan, required this.onHelp});

  final VoidCallback? onScan;
  final VoidCallback onHelp;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final rtl = Directionality.of(context) == TextDirection.rtl;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Container(
        padding: const EdgeInsets.all(5),
        decoration: _cardDeco(radius: 12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: _Pal.red.withValues(alpha: 0.55),
              width: 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: _Chip(
                      icon: Icons.auto_awesome,
                      label: l10n.smartTelemetry,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        const Icon(
                          Icons.verified,
                          size: 14,
                          color: _Pal.green,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            l10n.accuracyLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: SpTypography.labelSm.copyWith(
                              color: _Pal.green,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                l10n.plantFeelingSick,
                style: SpTypography.titleMd.copyWith(
                  fontWeight: FontWeight.w800,
                  height: 1.3,
                  color: _Pal.ink,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.aiDoctorDescription,
                style: SpTypography.bodyMd.copyWith(
                  fontSize: 13,
                  height: 1.5,
                  color: _Pal.muted,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Padding(
                      // Room for the hard shadow.
                      padding: EdgeInsetsDirectional.only(
                        end: 4,
                        bottom: 4,
                        start: rtl ? 0 : 0,
                      ),
                      child: DecoratedBox(
                        key: const Key('scan-my-plant'),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: _hardShadow(rtl, 3),
                        ),
                        child: Material(
                          color: _Pal.green,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: const BorderSide(color: _Pal.ink, width: 1.5),
                          ),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: onScan,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.photo_camera,
                                    size: 18,
                                    color: Colors.white,
                                  ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      l10n.scanMyPlant,
                                      overflow: TextOverflow.ellipsis,
                                      style: SpTypography.labelLg.copyWith(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white,
                                      ),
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
                  const SizedBox(width: 10),
                  Container(
                    key: const Key('doctor-help'),
                    width: 42,
                    height: 42,
                    margin: const EdgeInsets.only(bottom: 4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _Pal.card,
                      border: Border.all(color: _Pal.ink, width: 1.5),
                    ),
                    child: Material(
                      color: Colors.transparent,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: onHelp,
                        child: const Icon(
                          Icons.help_outline,
                          size: 20,
                          color: _Pal.green,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ───────────────────────────── Recommended ─────────────────────────────

class _RecommendedSection extends StatelessWidget {
  const _RecommendedSection({
    required this.plants,
    required this.isWishlisted,
    required this.onToggleWishlist,
    required this.onAddToCart,
    required this.onSeeAll,
  });

  final List<RecommendedPlant> plants;
  final bool Function(String plantId) isWishlisted;
  final void Function(String plantId) onToggleWishlist;
  final void Function(RecommendedPlant plant) onAddToCart;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final rtl = Directionality.of(context) == TextDirection.rtl;

    return Padding(
      padding: const EdgeInsets.only(top: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.recommendedForHome,
                        style: SpTypography.titleMd.copyWith(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: _Pal.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.handpickedPlants,
                        style: SpTypography.labelMd.copyWith(
                          fontWeight: FontWeight.w500,
                          color: _Pal.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  key: const Key('see-all'),
                  onPressed: onSeeAll,
                  style: TextButton.styleFrom(
                    foregroundColor: _Pal.red,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    minimumSize: const Size(0, 32),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l10n.seeAll,
                        style: SpTypography.labelMd.copyWith(
                          fontWeight: FontWeight.w800,
                          color: _Pal.red,
                          decoration: TextDecoration.underline,
                          decorationColor: _Pal.red,
                        ),
                      ),
                      Icon(
                        rtl ? Icons.chevron_left : Icons.chevron_right,
                        size: 18,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 300,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: plants.length,
              separatorBuilder: (_, __) => const SizedBox(width: 14),
              itemBuilder: (BuildContext context, int index) {
                final RecommendedPlant plant = plants[index];
                return _ProductCard(
                  plant: plant,
                  wishlisted: isWishlisted(plant.id),
                  onToggleWishlist: () => onToggleWishlist(plant.id),
                  onAdd: () => onAddToCart(plant),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({
    required this.plant,
    required this.wishlisted,
    required this.onToggleWishlist,
    required this.onAdd,
  });

  final RecommendedPlant plant;
  final bool wishlisted;
  final VoidCallback onToggleWishlist;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final (IconData badgeIcon, Color badgeColor, String badgeLabel) =
        switch (plant.badge) {
      PlantBadge.brightLight => (
          Icons.light_mode,
          _Pal.amber,
          l10n.brightLight,
        ),
      PlantBadge.petFriendly => (
          Icons.pets,
          _Pal.green,
          l10n.petFriendly,
        ),
      PlantBadge.patioReady => (
          Icons.deck,
          _Pal.muted,
          l10n.patioReady,
        ),
    };

    return SizedBox(
      width: 208,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: _cardDeco(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Arched photo with an ink outline.
            SizedBox(
              height: 160,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipPath(
                    clipper: _ArchClipper(),
                    child: Image.asset(
                      plant.imageAsset,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const ColoredBox(
                        color: _Pal.stone,
                        child: Icon(
                          Icons.eco_outlined,
                          size: 28,
                          color: _Pal.muted,
                        ),
                      ),
                    ),
                  ),
                  IgnorePointer(
                    child: CustomPaint(painter: _ArchBorderPainter()),
                  ),
                  PositionedDirectional(
                    bottom: 6,
                    start: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: _Pal.card,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: _Pal.ink, width: 1),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(badgeIcon, size: 12, color: badgeColor),
                          const SizedBox(width: 3),
                          Text(
                            badgeLabel,
                            style: SpTypography.labelSm.copyWith(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: _Pal.ink,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    bottom: 6,
                    end: 6,
                    child: InkWell(
                      key: Key('wishlist-${plant.id}'),
                      onTap: onToggleWishlist,
                      customBorder: const CircleBorder(),
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _Pal.card,
                          border: Border.all(color: _Pal.ink, width: 1),
                        ),
                        child: Icon(
                          wishlisted ? Icons.favorite : Icons.favorite_border,
                          size: 15,
                          color: wishlisted ? _Pal.red : _Pal.muted,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.star, size: 13, color: _Pal.amber),
                const SizedBox(width: 3),
                Text(
                  '${plant.rating}',
                  style: SpTypography.labelSm.copyWith(
                    fontWeight: FontWeight.w800,
                    color: _Pal.ink,
                  ),
                ),
                const SizedBox(width: 3),
                Text(
                  '(${plant.reviewCount})',
                  style: SpTypography.labelSm.copyWith(color: _Pal.muted),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              plant.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: SpTypography.labelLg.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: _Pal.ink,
              ),
            ),
            Text(
              plant.botanicalName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: SpTypography.labelSm.copyWith(
                fontStyle: FontStyle.italic,
                color: _Pal.muted,
              ),
            ),
            const Spacer(),
            Container(height: 1, color: _Pal.ink.withValues(alpha: 0.2)),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  plant.priceLabel,
                  style: SpTypography.bodyLg.copyWith(
                    fontSize: 16,
                    height: 1.2,
                    fontWeight: FontWeight.w900,
                    color: _Pal.red,
                  ),
                ),
                const Spacer(),
                Container(
                  key: Key('add-cart-${plant.id}'),
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _Pal.green,
                    border: Border.all(color: _Pal.ink, width: 1.5),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: onAdd,
                      child:
                          const Icon(Icons.add, size: 19, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ───────────────────────────── Services + tip ─────────────────────────────

/// Services banner and seasonal tip: side by side on wide screens,
/// stacked on phones.
class _BottomCards extends StatelessWidget {
  const _BottomCards({required this.onExplore});

  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
      child: LayoutBuilder(
        builder: (context, c) {
          final banner = _ServicesBanner(onExplore: onExplore);
          const tip = _SeasonalTip();

          if (c.maxWidth >= 700) {
            return IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: banner),
                  const SizedBox(width: 14),
                  const Expanded(child: tip),
                ],
              ),
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [banner, const SizedBox(height: 16), tip],
          );
        },
      ),
    );
  }
}

class _ServicesBanner extends StatelessWidget {
  const _ServicesBanner({required this.onExplore});

  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final rtl = Directionality.of(context) == TextDirection.rtl;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDeco(color: _Pal.stone),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: _Pal.card,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: _Pal.ink, width: 1.5),
                ),
                child: const Icon(Icons.yard, size: 24, color: _Pal.green),
              ),
              const SizedBox(width: 8),
              Flexible(child: _Chip(label: l10n.certifiedPros)),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            l10n.professionalGardenCare,
            style: SpTypography.titleMd.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: _Pal.ink,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.gardenServicesDescription,
            style: SpTypography.bodyMd.copyWith(
              fontSize: 13,
              height: 1.5,
              color: _Pal.muted,
            ),
          ),
          const SizedBox(height: 14),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Padding(
              padding: const EdgeInsetsDirectional.only(end: 3, bottom: 3),
              child: DecoratedBox(
                key: const Key('explore-services'),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: _hardShadow(rtl, 3),
                ),
                child: Material(
                  color: _Pal.card,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                    side: const BorderSide(color: _Pal.ink, width: 1.5),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: onExplore,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            l10n.exploreServices,
                            style: SpTypography.labelMd.copyWith(
                              fontWeight: FontWeight.w800,
                              color: _Pal.ink,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Icon(
                            rtl ? Icons.arrow_back : Icons.arrow_forward,
                            size: 16,
                            color: _Pal.green,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SeasonalTip extends StatelessWidget {
  const _SeasonalTip();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDeco(),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _Pal.stone,
              border: Border.all(color: _Pal.ink, width: 1.2),
            ),
            child: const Icon(Icons.lightbulb, size: 20, color: _Pal.amber),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  children: [
                    Text(
                      l10n.seasonalTip,
                      style: SpTypography.labelSm.copyWith(
                        fontWeight: FontWeight.w900,
                        color: _Pal.red,
                      ),
                    ),
                    Text(
                      l10n.springAwakening,
                      style: SpTypography.labelSm.copyWith(color: _Pal.muted),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.seasonalTipDescription,
                  style: SpTypography.bodyMd.copyWith(
                    fontSize: 13,
                    height: 1.5,
                    color: _Pal.ink,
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
