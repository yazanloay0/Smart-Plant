import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_typography.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../experts/experts_widgets.dart';
import '../../../seasonal/seasonal_data.dart';
import '../../../my_garden/my_garden_controller.dart';
import '../../../profile/application/account_controllers.dart';
import '../../../profile/help_support_screen.dart';
import '../../../weather/weather.dart';
import '../../application/home_controller.dart';
import '../widgets/home_sections.dart';
import '../../../../core/widgets/sp_image.dart';
import '../../../../core/widgets/sp_popover.dart';
import '../../../../core/widgets/sp_tatreez.dart';
import '../../../seasonal/seasonal_calendar_screen.dart';
import '../../../shell/quick_panels.dart';
import '../widgets/home_showcase.dart';
import '../widgets/home_posts.dart';
import '../widgets/home_why.dart';
import '../../../shell/presentation/top_actions.dart';
import '../../../posts/companies_section.dart';
import '../../../../core/widgets/sp_motion.dart';

// ───────────────────────────── Helpers ─────────────────────────────

/// The floating bottom nav is 106 dp tall; the scroll view flows behind it,
/// so the last section needs clearance (phones only - the web sidebar has no
/// bottom bar).
const double _kNavClearance = 130;

bool _isAr(BuildContext context) =>
    Localizations.localeOf(context).languageCode == 'ar';

BoxDecoration _cardDeco({Color color = SpPal.card, double radius = 12}) =>
    spInkCard(color: color, radius: radius);

/// Hard offset shadow (no blur), flipped in RTL.
List<BoxShadow> _hardShadow(bool rtl, [double d = 4]) => const [];

/// Arabic counts for the two labels that are built inside the controller.
String _arTasksDue(int n) {
  if (n == 0) return 'لا مهام اليوم';
  if (n == 1) return 'مهمة واحدة';
  if (n == 2) return 'مهمتان';
  if (n <= 10) return '$n مهام';
  return '$n مهمة';
}

String _arRemaining(int n) => n == 0 ? 'اكتملت جميعها' : 'المتبقي $n';

/// "Good morning, Ahmad" / "صباح الخير، أحمد", by the time of day.
String _greeting(bool ar, String fullName) {
  final first = fullName.trim().split(RegExp(r'\s+')).first;
  final h = DateTime.now().hour;
  final (en, arText) = h < 12
      ? ('Good morning', 'صباح الخير')
      : h < 18
          ? ('Good afternoon', 'مساء الخير')
          : ('Good evening', 'مساء الخير');
  if (first.isEmpty) return ar ? arText : en;
  return ar ? '$arText، $first' : '$en, $first';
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
    final int gardenCount = ref.watch(gardenProvider).length;
    final profile = ref.watch(profileProvider);
    final ar = _isAr(context);

    final int remaining = state.tasks.where((t) => !t.isDone).length;
    final String tasksDue = ar ? _arTasksDue(remaining) : state.tasksDueLabel;
    final String remainingLabel =
        ar ? _arRemaining(remaining) : state.remainingLabel;

    return LayoutBuilder(
      builder: (context, c) {
        final double bottom = c.maxWidth >= 1100 ? 40 : _kNavClearance;
        // Phones: one dark card with the greeting and the weather, then the
        // shortcuts, so the first screen is what people use most.
        final phone = c.maxWidth < 700;

        // A Material (not a plain coloured box) so the cards' tap colours
        // and backgrounds paint on top of the page, not hidden under it.
        return Material(
          color: SpPal.paper,
          child: SafeArea(
            bottom: false,
            // The bar stays at the top while the page scrolls under it.
            child: Column(
              children: [
                const SpTopActionsBar(),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.only(bottom: bottom),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1480),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Padding(
                              padding: EdgeInsets.fromLTRB(20, 8, 20, 0),
                              child: SpTatreezBand.subtle(cell: 2.5),
                            ),
                            if (phone) ...[
                              _PhoneHero(
                                greeting: _greeting(ar, profile.name),
                                tasksDueLabel: tasksDue,
                                hasTasks: remaining > 0,
                                plantCount: gardenCount,
                              ),
                              HomeQuickActions(onOpenDoctor: onOpenAiDoctor),
                              const HomeActiveOrder(),
                              const SizedBox(height: 4),
                              HomeAdsCarousel(onOpenDoctor: onOpenAiDoctor),
                            ] else ...[
                              _GreetingBlock(
                                greeting: _greeting(ar, profile.name),
                                tasksDueLabel: tasksDue,
                                plantCount: gardenCount,
                              ),
                              // Moving banner of ads, right above the weather.
                              HomeAdsCarousel(onOpenDoctor: onOpenAiDoctor),
                              const Padding(
                                padding: EdgeInsets.fromLTRB(20, 16, 20, 0),
                                child: WeatherCard(),
                              ),
                              const HomeActiveOrder(),
                              HomeQuickActions(onOpenDoctor: onOpenAiDoctor),
                            ],
                            const SizedBox(height: 16),
                            _PlantCareSection(
                              tasks: state.tasks,
                              remainingLabel: remainingLabel,
                              onToggle: controller.toggleTaskDone,
                            ),
                            // The store rows are spread out between the other
                            // sections, not stacked together.
                            const HomeProductsShowcase(),
                            const HomeOffersStrip(),
                            const HomeProductsShowcase(kind: HomeRow.rare),
                            const Padding(
                              padding: EdgeInsets.fromLTRB(20, 28, 20, 0),
                              child: ExpertsTeaser(),
                            ),
                            const HomeCompanies(),
                            const HomeProductsShowcase(
                                kind: HomeRow.bestSellers),
                            _DoctorTeaser(
                              checks: ref
                                  .watch(gardenProvider)
                                  .expand((p) => p.history)
                                  .where((e) =>
                                      e.kind == GardenEventKind.diagnosis)
                                  .length,
                              onScan: onOpenAiDoctor,
                              onHelp: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => const HelpSupportScreen(),
                                ),
                              ),
                            ),
                            const HomePosts(),
                            const HomeLandWatch(),
                            const _BottomCards(),
                            const HomeWhyUs(),
                            const _BrandFooter(),
                          ],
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

// ───────────────────────────── Greeting ─────────────────────────────

class _GreetingBlock extends StatelessWidget {
  const _GreetingBlock({
    required this.greeting,
    required this.tasksDueLabel,
    required this.plantCount,
  });

  final String greeting;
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
                  greeting,
                  maxLines: 2,
                  style: SpTypography.headlineLgMobile.copyWith(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    color: SpPal.ink,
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
            style:
                SpTypography.bodyMd.copyWith(color: SpPal.muted, height: 1.5),
          ),
        ],
      ),
    );
  }
}

/// Phones: the greeting, today's tasks and the weather in one dark card
/// at the top. The weather opens the full forecast.
class _PhoneHero extends StatelessWidget {
  const _PhoneHero({
    required this.greeting,
    required this.tasksDueLabel,
    required this.hasTasks,
    required this.plantCount,
  });

  final String greeting;
  final String tasksDueLabel;
  final bool hasTasks;
  final int plantCount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ar = _isAr(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: const Color(0xFF24543A),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Stack(
          children: [
            PositionedDirectional(
              end: -20,
              top: -20,
              child: SpTatreezMotif(
                cell: 10,
                color: Colors.white.withValues(alpha: 0.07),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              greeting,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: SpTypography.headlineMd.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              l10n.plantsHappyToday(plantCount),
                              maxLines: 2,
                              style: SpTypography.labelMd
                                  .copyWith(color: Colors.white70),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: hasTasks
                              ? SpPal.amber
                              : Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          tasksDueLabel,
                          style: SpTypography.labelSm.copyWith(
                            color: hasTasks ? SpPal.ink : Colors.white,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(height: 1, color: Colors.white12),
                  const SizedBox(height: 10),
                  WeatherStrip(
                    onTap: () => showSpPopover<void>(
                      context,
                      title: ar ? 'الطقس' : 'Weather',
                      icon: Icons.cloud_outlined,
                      builder: (_) => const WeatherCard(),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The Smart Planet logo, last thing on the home page.
class _BrandFooter extends StatelessWidget {
  const _BrandFooter();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 32, 20, 8),
      child: Column(
        children: [
          const SpTatreezBand.subtle(cell: 2.5),
          const SizedBox(height: 18),
          Image.asset(
            'assets/images/logo_smart_planet.png',
            height: 44,
            fit: BoxFit.contain,
          ),
          const SizedBox(height: 6),
          Text(
            '© ${DateTime.now().year} Smart Planet',
            style: SpTypography.labelSm.copyWith(color: SpPal.muted),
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
  });

  final String label;
  final bool showDot;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFEFE8DA),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: SpPal.green),
            const SizedBox(width: 6),
          ],
          if (showDot) ...[
            Container(
              width: 7,
              height: 7,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: SpPal.red,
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
                color: SpPal.ink,
                fontWeight: FontWeight.w800,
              ),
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
        Expanded(
          child: Text(
            title,
            style: SpTypography.titleMd.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: SpPal.ink,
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
          if (tasks.isEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: _cardDeco(),
              child: Row(
                children: [
                  const Icon(Icons.eco_outlined, color: SpPal.green),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      Localizations.localeOf(context).languageCode == 'ar'
                          ? 'لا توجد نباتات تحتاج إلى الري اليوم.'
                          : 'No plant needs water today. Your plants are fine.',
                      style: SpTypography.bodyMd.copyWith(color: SpPal.ink),
                    ),
                  ),
                ],
              ),
            ),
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
    final Color detailColor = isWater ? SpPal.green : SpPal.muted;

    return SpPress(
        child: Container(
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
                    color: task.isDone ? SpPal.muted : SpPal.ink,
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
                        (ar ? task.detailAr : task.detailLabel),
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
                    const Icon(Icons.schedule, size: 13, color: SpPal.muted),
                    const SizedBox(width: 4),
                    Text(
                      (ar ? task.scheduledAr : task.scheduledLabel),
                      style: SpTypography.labelSm.copyWith(color: SpPal.muted),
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
    ));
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
    final Color c = isWater ? SpPal.green : SpPal.red;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: SpPal.stone,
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
          color: done ? SpPal.green : SpPal.card,
          border: Border.all(color: kSpLine),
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
              color: done ? Colors.white : SpPal.green,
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
        border: Border.all(color: kSpLine),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(7),
        child: spImage(
          imageAsset.isEmpty ? 'missing' : imageAsset,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const ColoredBox(
            color: SpPal.stone,
            child: Icon(Icons.eco_outlined, size: 22, color: SpPal.muted),
          ),
        ),
      ),
    );
  }
}

// ───────────────────────────── AI doctor teaser ─────────────────────────────

/// Double frame (ink + thin red), like an embroidered panel.
class _DoctorTeaser extends StatelessWidget {
  const _DoctorTeaser({
    required this.onScan,
    required this.onHelp,
    required this.checks,
  });

  final VoidCallback? onScan;
  final VoidCallback onHelp;

  /// How many photo check-ups this user's plants had (from My garden).
  final int checks;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final rtl = Directionality.of(context) == TextDirection.rtl;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Container(
        padding: const EdgeInsets.all(5),
        decoration: _cardDeco(radius: 12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: _Chip(
                      icon: Icons.sensors,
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
                          color: SpPal.green,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            checks == 0
                                ? (rtl
                                    ? 'لم تفحص أي نبتة بعد'
                                    : 'No check-ups yet')
                                : (rtl
                                    ? 'فحصت $checks ${checks == 1 ? 'مرة' : 'مرات'}'
                                    : '$checks check-up${checks == 1 ? '' : 's'}'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: SpTypography.labelSm.copyWith(
                              color: SpPal.green,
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
                  color: SpPal.ink,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.aiDoctorDescription,
                style: SpTypography.bodyMd.copyWith(
                  fontSize: 13,
                  height: 1.5,
                  color: SpPal.muted,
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
                          color: SpPal.green,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: const BorderSide(color: Color(0x4D201B16)),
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
                      color: SpPal.card,
                      border: Border.all(color: kSpLine),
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
                          color: SpPal.green,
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

class _BottomCards extends StatelessWidget {
  const _BottomCards();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.fromLTRB(20, 24, 20, 12),
      child: _MonthTip(),
    );
  }
}

/// What to plant and how to care this month (from the planting calendar).
class _MonthTip extends StatelessWidget {
  const _MonthTip();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final month = DateTime.now().month;
    final m = kSeasonalCalendar[month - 1];

    Widget line(IconData icon, Color color, String title, String body) => Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 8),
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: '$title: ',
                      style: SpTypography.labelLg.copyWith(
                        color: SpPal.ink,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    TextSpan(
                      text: body,
                      style: SpTypography.bodyMd.copyWith(
                        color: SpPal.ink,
                        height: 1.55,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );

    return InkWell(
      key: const Key('home-seasonal'),
      onTap: () => showSeasonal(context),
      borderRadius: BorderRadius.circular(10),
      child: Ink(
        padding: const EdgeInsets.all(16),
        decoration: _cardDeco(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: SpPal.stone,
                    border: Border.all(color: kSpLine),
                  ),
                  child: const Icon(
                    Icons.calendar_month,
                    size: 20,
                    color: SpPal.amber,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.seasonTitle,
                        style: SpTypography.labelMd.copyWith(
                          color: SpPal.red,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        monthName(context, month),
                        style: SpTypography.titleMd.copyWith(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: SpPal.ink,
                        ),
                      ),
                    ],
                  ),
                ),
                _Chip(label: l10n.seasonThisMonth, showDot: true),
              ],
            ),
            const SizedBox(height: 10),
            const SpTatreezBand.subtle(
                cell: 2, pattern: SpTatreezPattern.cypress),
            const SizedBox(height: 12),
            line(
              Icons.yard_outlined,
              SpPal.green,
              l10n.seasonPlant,
              m.plant.of(context),
            ),
            const SizedBox(height: 8),
            line(
              Icons.tips_and_updates_outlined,
              SpPal.amber,
              l10n.seasonCare,
              m.care.of(context),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.seasonOpen,
                    style: SpTypography.labelLg.copyWith(
                      color: SpPal.red,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: 6),
                  // arrow_forward mirrors automatically in RTL.
                  const Icon(Icons.arrow_forward, size: 16, color: SpPal.red),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
