import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
<<<<<<< Updated upstream
import '../../application/home_controller.dart';

/// Bundled design assets (see assets/images/ and the README asset section).
/// The Stitch HTML hot-linked `lh3.googleusercontent.com` URLs that expire and
/// 404; local copies load instantly, work offline and never disappear.
const String _kLogoAsset = 'assets/images/logo_smart_planet.png';
const String _kAvatarAsset = 'assets/images/avatar_elena.png';

/// Refined palette the home dashboard layers on top of the shared tokens.
/// Values are lifted verbatim from the `smart_planet_home_dashboard` HTML so
/// the Flutter port stays pixel-faithful to the mock.
const Color _kPageBg = Color(0xFFFAFBF9); // body background
const Color _kInk = Color(0xFF17261E); // headings / strong values
const Color _kBody = Color(0xFF55655C); // supporting copy
const Color _kMuted = Color(0xFF738279); // micro labels / meta
const Color _kGreenDark = Color(0xFF1E4D36); // chips text, dark CTA, checks
const Color _kMintBg = Color(0xFFEBF4EE); // mint chip fill
const Color _kMintBorder = Color(0xFFD5E5DA); // mint chip hairline
const Color _kCardBorder = Color(0xFFEBEFE9); // white card hairline
const Color _kSoftFill = Color(0xFFF3F5F2); // photo placeholder / hairline
const Color _kDoneBg = Color(0xFFF3F6F3); // round check button rest state
const Color _kDoneBorder = Color(0xFFE3ECE6);
const Color _kAmberBg = Color(0xFFFFF7E8); // "Exposure" icon bubble
const Color _kAmberFg = Color(0xFFB07219);
const Color _kAmberStar = Color(0xFFF59E0B); // tailwind amber-500
const Color _kTempBg = Color(0xFFF3F5F4); // "Room Temp" icon bubble
const Color _kTempFg = Color(0xFF3B5445);
const Color _kTanBg = Color(0xFFF3F2EB); // "Fertilize" chip
const Color _kTanFg = Color(0xFF59523C);
const Color _kTanDot = Color(0xFF8C7A4E);
const Color _kWaterDetail = Color(0xFF2D6A4F); // care detail line (water)
const Color _kFertDetail = Color(0xFF4A6453); // care detail line (fertilize)
const Color _kHeartActive = Color(0xFFBA1A1A); // wishlist heart when filled

/// Card elevation from the mock: `0 2px 10px rgba(0,0,0,0.03)` and the taller
/// care-card variant at blur 12.
const List<BoxShadow> _kCardShadow = <BoxShadow>[
  BoxShadow(color: Color(0x08000000), offset: Offset(0, 2), blurRadius: 10),
];
const List<BoxShadow> _kTaskShadow = <BoxShadow>[
  BoxShadow(color: Color(0x08000000), offset: Offset(0, 2), blurRadius: 12),
=======
import '../../../../core/widgets/sp_brand_mark.dart';
import '../../../../core/widgets/sp_language_button.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../application/home_controller.dart';

const String _kAvatarAsset = 'assets/images/avatar_elena.png';

const Color _kPageBg = SpColors.surface;
const Color _kInk = SpColors.onSurface;
const Color _kBody = SpColors.onSurfaceVariant;
const Color _kMuted = SpColors.outline;
const Color _kGreenDark = SpColors.primary;
const Color _kMintBg = SpColors.surfaceContainerLow;
const Color _kMintBorder = SpColors.surfaceVariant;
const Color _kCardBorder = SpColors.hairline;
const Color _kSoftFill = SpColors.surfaceContainerLow;
const Color _kDoneBg = SpColors.surfaceContainerLow;
const Color _kDoneBorder = SpColors.hairline;
const Color _kAmberBg = SpColors.surfaceContainerLow;
const Color _kAmberFg = SpColors.warning;
const Color _kAmberStar = SpColors.warning;
const Color _kTempBg = SpColors.surfaceContainer;
const Color _kTempFg = SpColors.primaryContainer;
const Color _kTanBg = SpColors.surfaceContainer;
const Color _kTanFg = SpColors.onSecondaryContainer;
const Color _kTanDot = SpColors.secondary;
const Color _kWaterDetail = SpColors.primaryContainer;
const Color _kFertDetail = SpColors.onSurfaceVariant;
const Color _kHeartActive = SpColors.danger;
const Color _kGreenMid = SpColors.primaryContainer;
const Color _kPatioFg = SpColors.onSurfaceVariant;
const Color _kTipDot = SpColors.outlineVariant;

const List<BoxShadow> _kCardShadow = [
  BoxShadow(
    color: SpColors.cardShadow,
    offset: Offset(0, 2),
    blurRadius: 10,
  ),
];

const List<BoxShadow> _kTaskShadow = [
  BoxShadow(
    color: SpColors.headerShadow,
    offset: Offset(0, 2),
    blurRadius: 12,
  ),
>>>>>>> Stashed changes
];

/// The floating bottom nav is 106 dp tall (see [SpBottomNavBar]); with
/// `extendBody: true` the scroll view flows behind it, so the last section
/// needs clearance plus a little breathing room.
const double _kNavClearance = 130;

/// `smart_planet_home_dashboard` - the Home tab, ported from the Stitch home
/// mock the bottom navigation bar (v1.8) came from. Same source, now the
/// WHOLE page instead of just its bottom strip:
///
///   logo + Smart Planet + bell/bag/avatar  -> _HomeHeader
///   "Good morning, Elena" + tasks chip     -> _GreetingBlock
///   Moisture / Exposure / Room Temp cards  -> _TelemetrySnapshot
///   "Today's Plant Care" + done toggles    -> _PlantCareSection
///   "Smart Telemetry" AI-doctor teaser     -> _DoctorTeaser
///   "Recommended For Your Home" carousel   -> _RecommendedSection
///   "Need professional garden care?"       -> _ServicesBanner
///   "Seasonal Tip" footnote                -> _SeasonalTip
///
/// State lives in [homeControllerProvider]; this widget is a pure reflection
/// of it. Buttons whose feature modules do not exist yet (notifications,
/// store, profile, services) answer with the same honest floating SnackBar
/// stub the sign-up screen uses. "Scan My Plant" is real navigation: it asks
/// the shell to switch to the AI Doctor tab.
class HomeScreen extends ConsumerWidget {
<<<<<<< Updated upstream
  const HomeScreen({super.key, this.onOpenAiDoctor});
=======
  const HomeScreen({
    super.key,
    this.onOpenAiDoctor,
    this.onOpenStore,
    this.onOpenProfile,
  });
>>>>>>> Stashed changes

  /// Called by "Scan My Plant". The shell passes a callback that flips the
  /// tab bar to the AI Doctor destination - the first real cross-tab wire.
  final VoidCallback? onOpenAiDoctor;

<<<<<<< Updated upstream
=======
  final VoidCallback? onOpenStore;

  final VoidCallback? onOpenProfile;

>>>>>>> Stashed changes
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final HomeState state = ref.watch(homeControllerProvider);
    final HomeController controller = ref.read(homeControllerProvider.notifier);

    return Container(
      color: _kPageBg,
      child: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          // Fixed 130 dp clearance because the floating nav height is fixed.
          padding: const EdgeInsets.only(bottom: _kNavClearance),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
<<<<<<< Updated upstream
              _HomeHeader(cartItemCount: state.cartItemCount),
=======
              _HomeHeader(
                cartItemCount: state.cartItemCount,
                onOpenCart: onOpenStore,
                onOpenProfile: onOpenProfile,
              ),
>>>>>>> Stashed changes
              _GreetingBlock(
                tasksDueLabel: state.tasksDueLabel,
                plantCount: state.plantCount,
              ),
              const _TelemetrySnapshot(),
              const SizedBox(height: 16),
              _PlantCareSection(
                tasks: state.tasks,
                remainingLabel: state.remainingLabel,
                onToggle: controller.toggleTaskDone,
              ),
              _DoctorTeaser(
                onScan: onOpenAiDoctor,
                onHelp: () => _showModuleStub(context, 'AI diagnosis guide'),
              ),
              _RecommendedSection(
                plants: state.plants,
                isWishlisted: state.isWishlisted,
                onToggleWishlist: controller.toggleWishlist,
                onAddToCart: (RecommendedPlant plant) {
                  controller.addToCart(plant.id);
                  _showAddedToCart(context, plant.name);
                },
                onSeeAll: () => _showModuleStub(context, 'Store'),
              ),
              _ServicesBanner(
                onExplore: () => _showModuleStub(context, 'Garden Services'),
              ),
              const _SeasonalTip(),
            ],
          ),
        ),
      ),
    );
  }
}

/// Floating SnackBar stub for controls whose feature module ships later -
/// same contract as the sign-up screen's social/legal buttons.
void _showModuleStub(BuildContext context, String module) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: SpColors.onSurface,
        content: Text(
          '$module ships with its own feature module.',
          style: SpTypography.bodyMd
              .copyWith(color: SpColors.surfaceContainerLowest),
        ),
      ),
    );
}

void _showAddedToCart(BuildContext context, String plantName) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: SpColors.onSurface,
        content: Text(
          '$plantName added to your cart.',
          style: SpTypography.bodyMd
              .copyWith(color: SpColors.surfaceContainerLowest),
        ),
      ),
    );
}

<<<<<<< Updated upstream
// -----------------------------------------------------------------------------
// Header: brand, breadcrumb and the three tappable entry points
// -----------------------------------------------------------------------------
class _HomeHeader extends StatelessWidget {
  const _HomeHeader({required this.cartItemCount});

  final int cartItemCount;

  void _stub(BuildContext context, String module) =>
      _showModuleStub(context, module);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 12, 12),
      child: Row(
        children: [
          // Logo mark. h-8 in the mock; the bundled PNG carries the full
          // wordmark, so the Text("Smart Planet") next to it mirrors the
          // mock's separate title element.
          Image.asset(
            _kLogoAsset,
            height: 32,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Icon(
              Icons.local_florist,
              size: 28,
              color: SpColors.primary,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Smart Planet',
                  style: SpTypography.titleMd.copyWith(
                    color: SpColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
=======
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
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool showBell = constraints.maxWidth >= 420;
        return Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 12, 12),
          child: Row(
            children: [
              const SpBrandMark(),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
>>>>>>> Stashed changes
                  children: [
                    Text(
<<<<<<< Updated upstream
                      'Home',
                      style: SpTypography.labelSm
                          .copyWith(color: SpColors.onSurfaceVariant),
=======
                      l10n.appName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: SpTypography.titleMd.copyWith(
                        fontSize: 17,
                        color: SpColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
>>>>>>> Stashed changes
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(
                          Icons.home_outlined,
                          size: 12,
                          color: SpColors.primary,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            l10n.home,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: SpTypography.labelSm.copyWith(
                              color: SpColors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
<<<<<<< Updated upstream
              ],
            ),
          ),
          _HeaderIconButton(
            key: const Key('header-bell'),
            icon: Icons.notifications_outlined,
            semanticLabel: 'Notifications',
            showDot: true,
            onPressed: () => _stub(context, 'Notifications'),
          ),
          _HeaderIconButton(
            key: const Key('header-cart'),
            icon: Icons.shopping_bag_outlined,
            semanticLabel: 'Shopping cart',
            badgeLabel: '$cartItemCount',
            onPressed: () => _stub(context, 'Store'),
          ),
          const SizedBox(width: 4),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: InkWell(
              key: const Key('header-avatar'),
              onTap: () => _stub(context, 'Profile'),
              customBorder: const CircleBorder(),
              child: CircleAvatar(
                radius: 16,
                // ring-2 ring-primary/20 from the mock.
                backgroundColor: SpColors.primary.withValues(alpha: 0.2),
                child: ClipOval(
                  child: Image.asset(
                    _kAvatarAsset,
                    width: 28,
                    height: 28,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const ColoredBox(
                      color: SpColors.surfaceContainerHigh,
                      child: Icon(
                        Icons.person,
                        size: 16,
                        color: SpColors.primary,
=======
              ),
              const SpLanguageButton(),
              if (showBell)
                _HeaderIconButton(
                  key: const Key('header-bell'),
                  icon: Icons.notifications_outlined,
                  semanticLabel: l10n.notifications,
                  showDot: true,
                  onPressed: () => _showModuleStub(
                    context,
                    l10n.notifications,
                  ),
                ),
              _HeaderIconButton(
                key: const Key('header-cart'),
                icon: Icons.shopping_bag_outlined,
                semanticLabel: l10n.shoppingCart,
                badgeLabel: '$cartItemCount',
                onPressed:
                    onOpenCart ?? () => _showModuleStub(context, l10n.store),
              ),
              const SizedBox(width: 4),
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: InkWell(
                  key: const Key('header-avatar'),
                  onTap: onOpenProfile ??
                      () => _showModuleStub(context, l10n.profile),
                  customBorder: const CircleBorder(),
                  child: CircleAvatar(
                    radius: 16,
                    backgroundColor: SpColors.primary.withValues(alpha: 0.2),
                    child: ClipOval(
                      child: Image.asset(
                        _kAvatarAsset,
                        width: 28,
                        height: 28,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const ColoredBox(
                          color: SpColors.surfaceContainerHigh,
                          child: Icon(
                            Icons.person,
                            size: 16,
                            color: SpColors.primary,
                          ),
                        ),
>>>>>>> Stashed changes
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// 44 dp round header button with optional green presence dot (bell) or count
/// badge (bag) - the two absolute-positioned garnishes from the mock.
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
              Icon(icon, size: 22, color: SpColors.onSurface),
              if (showDot)
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: SpColors.primary,
                    ),
                  ),
                ),
              if (badgeLabel != null)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    width: 16,
                    height: 16,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: SpColors.primaryContainer,
                    ),
                    child: Text(
                      badgeLabel!,
                      style: SpTypography.labelSm.copyWith(
                        color: SpColors.onPrimary,
                        fontSize: 10,
                        height: 1,
                        fontWeight: FontWeight.w600,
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

<<<<<<< Updated upstream
// -----------------------------------------------------------------------------
// Greeting: headline + live "N tasks due" chip + one-line subtitle
// -----------------------------------------------------------------------------
=======
>>>>>>> Stashed changes
class _GreetingBlock extends StatelessWidget {
  const _GreetingBlock({
    required this.tasksDueLabel,
    required this.plantCount,
  });

  final String tasksDueLabel;
  final int plantCount;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                // The mock wraps the greeting onto two lines at phone width;
                // the explicit break keeps that shape at any width.
                child: Text(
                  'Good morning,\nElena',
                  maxLines: 2,
                  style: SpTypography.headlineLgMobile.copyWith(
                    fontSize: 24,
                    color: _kInk,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              _PillChip(
                label: tasksDueLabel,
                showDot: true,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            "Let's keep your $plantCount plants happy and thriving today.",
            style: SpTypography.bodyMd.copyWith(color: _kBody),
          ),
        ],
      ),
    );
  }
}

/// Mint pill used for "2 tasks due", "2 Remaining" and "Smart Telemetry".
/// The mock pulses the little dot (`animate-pulse`); the static dot keeps the
/// widget const-friendly and avoids a needless animation controller.
class _PillChip extends StatelessWidget {
  const _PillChip({required this.label, this.showDot = false, this.icon});

  final String label;
  final bool showDot;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _kMintBg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: _kMintBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: _kGreenDark),
            const SizedBox(width: 6),
          ],
          if (showDot) ...[
            Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: _kGreenDark,
              ),
            ),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: SpTypography.labelMd.copyWith(color: _kGreenDark),
          ),
        ],
      ),
    );
  }
}

<<<<<<< Updated upstream
// -----------------------------------------------------------------------------
// Telemetry snapshot: Moisture / Exposure / Room Temp
// -----------------------------------------------------------------------------
=======
>>>>>>> Stashed changes
class _TelemetrySnapshot extends StatelessWidget {
  const _TelemetrySnapshot();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: _StatCard(
              icon: Icons.water_drop,
              circleColor: _kMintBg,
              iconColor: _kGreenDark,
              label: 'Moisture',
              value: '64%',
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: _StatCard(
              icon: Icons.wb_sunny,
              circleColor: _kAmberBg,
              iconColor: _kAmberFg,
              label: 'Exposure',
              value: 'Optimum',
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: _StatCard(
              icon: Icons.thermostat,
              circleColor: _kTempBg,
              iconColor: _kTempFg,
              label: 'Room Temp',
              value: '22\u00B0C',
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
    required this.circleColor,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color circleColor;
  final Color iconColor;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: SpColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _kCardBorder),
        boxShadow: _kCardShadow,
      ),
      child: Column(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: circleColor,
            ),
            child: Icon(icon, size: 17, color: iconColor),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: SpTypography.labelSm.copyWith(color: _kMuted),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: SpTypography.bodyLg.copyWith(
              fontSize: 16,
              height: 1.2,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
              color: _kInk,
            ),
          ),
        ],
      ),
    );
  }
}

<<<<<<< Updated upstream
/// Shared section heading row: optional leading icon, bold title, optional
/// trailing mint pill. Used by "Today's Plant Care" and (without icon/pill)
/// as the base of "Recommended For Your Home".
=======
>>>>>>> Stashed changes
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
          Icon(leadingIcon, size: 20, color: _kGreenDark),
          const SizedBox(width: 8),
        ],
        Expanded(
          child: Text(
            title,
            style: SpTypography.titleMd.copyWith(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.2,
              color: _kInk,
            ),
          ),
        ),
        if (trailingLabel != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: _kMintBg,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: _kMintBorder),
            ),
            child: Text(
              trailingLabel!,
              style: SpTypography.labelMd.copyWith(color: _kGreenDark),
            ),
          ),
      ],
    );
  }
}

<<<<<<< Updated upstream
/// Two more mock greens used across sections (care detail line, badges).
const Color _kGreenMid = Color(0xFF2D6A4F);
const Color _kPatioFg = Color(0xFF364D3C);
const Color _kTipDot = Color(0xFF8EA898);

// -----------------------------------------------------------------------------
// Section A: Today's Plant Care (task cards with live done toggles)
// -----------------------------------------------------------------------------
=======
>>>>>>> Stashed changes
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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SectionHeader(
            leadingIcon: Icons.checklist,
            title: "Today's Plant Care",
            trailingLabel: remainingLabel,
          ),
          const SizedBox(height: 12),
          for (int i = 0; i < tasks.length; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            _CareTaskCard(task: tasks[i], onToggle: onToggle),
          ],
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
    final Color detailColor =
        task.kind == CareTaskKind.water ? _kWaterDetail : _kFertDetail;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: SpColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _kCardBorder),
        boxShadow: _kTaskShadow,
      ),
      child: Row(
        children: [
          _PlantPhotoBox(imageAsset: task.imageAsset),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        task.plantName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: SpTypography.labelLg.copyWith(
                          fontWeight: FontWeight.w600,
                          color: task.isDone ? _kMuted : _kInk,
                          decoration: task.isDone
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    _TaskChip(kind: task.kind),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      task.kind == CareTaskKind.water
                          ? Icons.water_drop
                          : Icons.compost,
                      size: 15,
                      color: detailColor,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        task.detailLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: SpTypography.bodyMd.copyWith(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: detailColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    const Icon(Icons.schedule, size: 13, color: _kMuted),
                    const SizedBox(width: 4),
                    Text(
                      task.scheduledLabel,
                      style: SpTypography.labelSm.copyWith(color: _kMuted),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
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

/// Status pill on a care card: mint "Needs Water" or tan "Fertilize".
class _TaskChip extends StatelessWidget {
  const _TaskChip({required this.kind});

  final CareTaskKind kind;

  @override
  Widget build(BuildContext context) {
    final bool isWater = kind == CareTaskKind.water;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: isWater ? _kMintBg : _kTanBg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isWater ? _kGreenDark : _kTanDot,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            isWater ? 'Needs Water' : 'Fertilize',
            style: SpTypography.labelSm
                .copyWith(color: isWater ? _kGreenDark : _kTanFg),
          ),
        ],
      ),
    );
  }
}

/// The round check button. Rest state is the soft mint chip from the mock;
/// done state fills dark green with a white check (the mock's hover state,
/// promoted to a persistent "done" look).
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
    return Semantics(
      button: true,
      label: done ? 'Task completed' : 'Mark task done',
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: done ? _kGreenDark : _kDoneBg,
          border: Border.all(color: done ? _kGreenDark : _kDoneBorder),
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
              size: 20,
              color: done ? Colors.white : _kGreenDark,
            ),
          ),
        ),
      ),
    );
  }
}

/// 56 dp rounded photo with the mock's soft placeholder behind it.
class _PlantPhotoBox extends StatelessWidget {
  const _PlantPhotoBox({required this.imageAsset});

  final String imageAsset;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: 56,
        height: 56,
        child: Image.asset(
          imageAsset,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const ColoredBox(
            color: _kSoftFill,
            child: Icon(Icons.eco_outlined, size: 20, color: _kMuted),
          ),
        ),
      ),
    );
  }
}

<<<<<<< Updated upstream
// -----------------------------------------------------------------------------
// Section B: Smart Telemetry - the AI Plant Doctor teaser
// -----------------------------------------------------------------------------
=======
>>>>>>> Stashed changes
class _DoctorTeaser extends StatelessWidget {
  const _DoctorTeaser({required this.onScan, required this.onHelp});

  final VoidCallback? onScan;
  final VoidCallback onHelp;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: SpColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: _kCardBorder),
          boxShadow: _kCardShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const _PillChip(
                  icon: Icons.auto_awesome,
                  label: 'Smart Telemetry',
                ),
                const Spacer(),
                const Icon(Icons.verified, size: 13, color: _kGreenMid),
                const SizedBox(width: 4),
                Text(
                  '98% Accuracy',
                  style: SpTypography.labelSm.copyWith(
                    color: _kGreenMid,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Is your plant feeling sick or drooping?',
              style: SpTypography.titleMd.copyWith(
                fontWeight: FontWeight.w700,
                height: 1.25,
                color: _kInk,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Scan leaves with AI camera to detect nutrient deficiency, '
              'pests, or watering issues in seconds.',
              style: SpTypography.bodyMd.copyWith(
                fontSize: 13,
                height: 1.45,
                color: _kBody,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Container(
                    key: const Key('scan-my-plant'),
                    decoration: BoxDecoration(
<<<<<<< Updated upstream
                      borderRadius: BorderRadius.circular(999),
                      boxShadow: const <BoxShadow>[
                        // rgba(30, 77, 54, 0.2) glow from the mock.
=======
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: const [
>>>>>>> Stashed changes
                        BoxShadow(
                          color: Color(0x331B4D3E),
                          offset: Offset(0, 2),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                    child: Material(
                      color: _kGreenDark,
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: onScan,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.photo_camera,
                                size: 18,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Scan My Plant',
                                style: SpTypography.labelLg.copyWith(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  key: const Key('doctor-help'),
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _kDoneBg,
                    border: Border.all(color: _kDoneBorder),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: onHelp,
                      child: const Icon(
                        Icons.help_outline,
                        size: 18,
                        color: _kGreenDark,
                      ),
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

<<<<<<< Updated upstream
// -----------------------------------------------------------------------------
// Section C: Recommended For Your Home (horizontal product carousel)
// -----------------------------------------------------------------------------
=======
>>>>>>> Stashed changes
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
    return Padding(
      padding: const EdgeInsets.only(top: 24),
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
                        'Recommended For Your Home',
                        style: SpTypography.titleMd.copyWith(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.2,
                          color: _kInk,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Handpicked for your indoor microclimate',
                        style: SpTypography.labelMd
                            .copyWith(fontWeight: FontWeight.w500, color: _kMuted),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  key: const Key('see-all'),
                  onPressed: onSeeAll,
                  style: TextButton.styleFrom(
                    foregroundColor: _kGreenDark,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    minimumSize: const Size(0, 32),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'See All',
                        style: SpTypography.labelMd
                            .copyWith(fontWeight: FontWeight.w600),
                      ),
                      const Icon(Icons.chevron_right, size: 15),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 296,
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
    final (IconData badgeIcon, Color badgeColor, String badgeLabel) =
        switch (plant.badge) {
          PlantBadge.brightLight => (
              Icons.light_mode,
              _kAmberFg,
              'Bright Light',
            ),
          PlantBadge.petFriendly => (
              Icons.pets,
              _kGreenMid,
              'Pet Friendly',
            ),
          PlantBadge.patioReady => (
              Icons.deck,
              _kPatioFg,
              'Patio Ready',
            ),
        };

    return SizedBox(
      width: 208,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: SpColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: _kCardBorder),
          boxShadow: _kCardShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    height: 160,
                    width: double.infinity,
                    child: Image.asset(
                      plant.imageAsset,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const ColoredBox(
                        color: _kSoftFill,
                        child: Icon(
                          Icons.eco_outlined,
                          size: 28,
                          color: _kMuted,
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.95),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: _kCardBorder),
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
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.1,
                            color: _kInk,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: InkWell(
                    key: Key('wishlist-${plant.id}'),
                    onTap: onToggleWishlist,
                    customBorder: const CircleBorder(),
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.9),
                        border: Border.all(color: _kCardBorder),
                      ),
                      child: Icon(
                        wishlisted ? Icons.favorite : Icons.favorite_border,
                        size: 15,
                        color: wishlisted ? _kHeartActive : _kMuted,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.star, size: 13, color: _kAmberStar),
                const SizedBox(width: 3),
                Text(
                  '${plant.rating}',
                  style: SpTypography.labelSm.copyWith(
                    fontWeight: FontWeight.w700,
                    color: _kInk,
                  ),
                ),
                const SizedBox(width: 3),
                Text(
                  '(${plant.reviewCount})',
                  style: SpTypography.labelSm.copyWith(color: _kMuted),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              plant.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: SpTypography.labelLg.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.1,
                color: _kInk,
              ),
            ),
            Text(
              plant.botanicalName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: SpTypography.labelSm.copyWith(
                fontStyle: FontStyle.italic,
                color: _kMuted,
              ),
            ),
            const Spacer(),
            Container(height: 1, color: _kSoftFill),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  plant.priceLabel,
                  style: SpTypography.bodyLg.copyWith(
                    fontSize: 16,
                    height: 1.2,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                    color: _kGreenDark,
                  ),
                ),
                const Spacer(),
                Container(
                  key: Key('add-cart-${plant.id}'),
                  width: 32,
                  height: 32,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: _kGreenDark,
                  ),
                  child: Material(
                    color: Colors.transparent,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: onAdd,
                      child: const Icon(Icons.add, size: 18, color: Colors.white),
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

<<<<<<< Updated upstream
// -----------------------------------------------------------------------------
// Section D: Garden services banner
// -----------------------------------------------------------------------------
=======
>>>>>>> Stashed changes
class _ServicesBanner extends StatelessWidget {
  const _ServicesBanner({required this.onExplore});

  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: SpColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: _kCardBorder),
          boxShadow: _kCardShadow,
        ),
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
                    color: _kMintBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: _kMintBorder),
                  ),
                  child: const Icon(Icons.yard, size: 24, color: _kGreenDark),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: _kPageBg,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: _kCardBorder),
                  ),
                  child: Text(
                    'Certified Pros',
                    style: SpTypography.labelSm.copyWith(
                      fontWeight: FontWeight.w600,
                      color: _kGreenDark,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Need professional garden care?',
              style: SpTypography.titleMd.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: _kInk,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Book top-rated local landscape designers, repotting '
              'specialists, and automatic irrigation technicians.',
              style: SpTypography.bodyMd.copyWith(
                fontSize: 13,
                height: 1.45,
                color: _kBody,
              ),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: _MintPillButton(
                key: const Key('explore-services'),
                label: 'Explore Services',
                icon: Icons.arrow_forward,
                onTap: onExplore,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Mint pill CTA ("Explore Services") - border, fill and arrow straight
/// from the mock.
class _MintPillButton extends StatelessWidget {
  const _MintPillButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _kMintBg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: _kMintBorder),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: SpTypography.labelMd.copyWith(color: _kGreenDark),
                ),
                const SizedBox(width: 6),
                Icon(icon, size: 16, color: _kGreenDark),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

<<<<<<< Updated upstream
// -----------------------------------------------------------------------------
// Section E: Seasonal care tip footnote
// -----------------------------------------------------------------------------
=======
>>>>>>> Stashed changes
class _SeasonalTip extends StatelessWidget {
  const _SeasonalTip();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: SpColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: _kCardBorder),
          boxShadow: _kCardShadow,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _kMintBg,
                border: Border.all(color: _kMintBorder),
              ),
              child: const Icon(Icons.lightbulb, size: 20, color: _kGreenDark),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'SEASONAL TIP',
                        style: SpTypography.labelSm.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.1,
                          color: _kGreenDark,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        width: 4,
                        height: 4,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: _kTipDot,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Spring Awakening',
                        style: SpTypography.labelSm.copyWith(color: _kMuted),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Time to inspect soil aeration and gradually increase '
                    'watering schedules. New shoots absorb 25% more moisture '
                    'this month!',
                    style: SpTypography.bodyMd.copyWith(
                      fontSize: 13,
                      height: 1.45,
                      color: SpColors.onSurfaceVariant,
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
