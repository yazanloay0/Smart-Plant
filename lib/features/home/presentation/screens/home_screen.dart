import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../application/home_controller.dart';

const String _kLogoAsset = 'assets/images/logo_smart_planet.png';
const String _kAvatarAsset = 'assets/images/avatar_elena.png';

const Color _kPageBg = Color(0xFFFAFBF9);
const Color _kInk = Color(0xFF17261E);
const Color _kBody = Color(0xFF55655C);
const Color _kMuted = Color(0xFF738279);
const Color _kGreenDark = Color(0xFF1E4D36);
const Color _kMintBg = Color(0xFFEBF4EE);
const Color _kMintBorder = Color(0xFFD5E5DA);
const Color _kCardBorder = Color(0xFFEBEFE9);
const Color _kSoftFill = Color(0xFFF3F5F2);
const Color _kDoneBg = Color(0xFFF3F6F3);
const Color _kDoneBorder = Color(0xFFE3ECE6);
const Color _kAmberBg = Color(0xFFFFF7E8);
const Color _kAmberFg = Color(0xFFB07219);
const Color _kAmberStar = Color(0xFFF59E0B);
const Color _kTempBg = Color(0xFFF3F5F4);
const Color _kTempFg = Color(0xFF3B5445);
const Color _kTanBg = Color(0xFFF3F2EB);
const Color _kTanFg = Color(0xFF59523C);
const Color _kTanDot = Color(0xFF8C7A4E);
const Color _kWaterDetail = Color(0xFF2D6A4F);
const Color _kFertDetail = Color(0xFF4A6453);
const Color _kHeartActive = Color(0xFFBA1A1A);
const Color _kGreenMid = Color(0xFF2D6A4F);
const Color _kPatioFg = Color(0xFF364D3C);
const Color _kTipDot = Color(0xFF8EA898);

const List<BoxShadow> _kCardShadow = [
  BoxShadow(
    color: Color(0x08000000),
    offset: Offset(0, 2),
    blurRadius: 10,
  ),
];

const List<BoxShadow> _kTaskShadow = [
  BoxShadow(
    color: Color(0x08000000),
    offset: Offset(0, 2),
    blurRadius: 12,
  ),
];

const double _kNavClearance = 130;

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key, this.onOpenAiDoctor, this.onOpenStore});

  final VoidCallback? onOpenAiDoctor;

  /// Called by the recommended section's "See All" and the header cart
  /// button. The shell passes a callback that flips the tab bar to the
  /// Store destination. Standalone it falls back to the stub.
  final VoidCallback? onOpenStore;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final HomeState state = ref.watch(homeControllerProvider);
    final HomeController controller = ref.read(homeControllerProvider.notifier);

    return Container(
      color: _kPageBg,
      child: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: _kNavClearance),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _HomeHeader(
                cartItemCount: state.cartItemCount,
                onOpenCart: onOpenStore,
              ),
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
                onHelp: () => _showModuleStub(
                  context,
                  l10n.aiDiagnosisGuide,
                ),
              ),
              _RecommendedSection(
                plants: state.plants,
                isWishlisted: state.isWishlisted,
                onToggleWishlist: controller.toggleWishlist,
                onAddToCart: (plant) {
                  controller.addToCart(plant.id);
                  _showAddedToCart(context, plant.name);
                },
                onSeeAll:
                    onOpenStore ?? () => _showModuleStub(context, l10n.store),
              ),
              _ServicesBanner(
                onExplore: () => _showModuleStub(
                  context,
                  l10n.gardenServices,
                ),
              ),
              const _SeasonalTip(),
            ],
          ),
        ),
      ),
    );
  }
}

void _showModuleStub(BuildContext context, String module) {
  final l10n = AppLocalizations.of(context)!;

  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: SpColors.onSurface,
        content: Text(
          l10n.moduleComingSoon(module),
          style: SpTypography.bodyMd.copyWith(
            color: SpColors.surfaceContainerLowest,
          ),
        ),
      ),
    );
}

void _showAddedToCart(BuildContext context, String plantName) {
  final l10n = AppLocalizations.of(context)!;

  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: SpColors.onSurface,
        content: Text(
          l10n.plantAddedToCart(plantName),
          style: SpTypography.bodyMd.copyWith(
            color: SpColors.surfaceContainerLowest,
          ),
        ),
      ),
    );
}

// -----------------------------------------------------------------------------
// Header
// -----------------------------------------------------------------------------

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({
    required this.cartItemCount,
    this.onOpenCart,
  });

  final int cartItemCount;
  final VoidCallback? onOpenCart;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 12, 12),
      child: Row(
        children: [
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
                  l10n.appName,
                  style: SpTypography.titleMd.copyWith(
                    color: SpColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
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
                    Text(
                      l10n.home,
                      style: SpTypography.labelSm.copyWith(
                        color: SpColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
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
            onPressed: onOpenCart ?? () => _showModuleStub(context, l10n.store),
          ),
          const SizedBox(width: 4),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 8),
            child: InkWell(
              key: const Key('header-avatar'),
              onTap: () => _showModuleStub(context, l10n.profile),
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
                PositionedDirectional(
                  top: 10,
                  end: 10,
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
                PositionedDirectional(
                  top: 8,
                  end: 8,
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

// -----------------------------------------------------------------------------
// Greeting
// -----------------------------------------------------------------------------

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
            l10n.plantsHappyToday(plantCount),
            style: SpTypography.bodyMd.copyWith(color: _kBody),
          ),
        ],
      ),
    );
  }
}

class _PillChip extends StatelessWidget {
  const _PillChip({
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

// -----------------------------------------------------------------------------
// Telemetry
// -----------------------------------------------------------------------------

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
              circleColor: _kMintBg,
              iconColor: _kGreenDark,
              label: l10n.moisture,
              value: '64%',
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _StatCard(
              icon: Icons.wb_sunny,
              circleColor: _kAmberBg,
              iconColor: _kAmberFg,
              label: l10n.exposure,
              value: l10n.optimal,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _StatCard(
              icon: Icons.thermostat,
              circleColor: _kTempBg,
              iconColor: _kTempFg,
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
        borderRadius: BorderRadius.circular(16),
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
            textAlign: TextAlign.center,
            style: SpTypography.labelSm.copyWith(color: _kMuted),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            textAlign: TextAlign.center,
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

// -----------------------------------------------------------------------------
// Shared section header
// -----------------------------------------------------------------------------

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
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 3,
            ),
            decoration: BoxDecoration(
              color: _kMintBg,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: _kMintBorder),
            ),
            child: Text(
              trailingLabel!,
              style: SpTypography.labelMd.copyWith(
                color: _kGreenDark,
              ),
            ),
          ),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// Plant care
// -----------------------------------------------------------------------------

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
          for (int i = 0; i < tasks.length; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            _CareTaskCard(
              task: tasks[i],
              onToggle: onToggle,
            ),
          ],
        ],
      ),
    );
  }
}

class _CareTaskCard extends StatelessWidget {
  const _CareTaskCard({
    required this.task,
    required this.onToggle,
  });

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
        borderRadius: BorderRadius.circular(16),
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
                    const Icon(
                      Icons.schedule,
                      size: 13,
                      color: _kMuted,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      task.scheduledLabel,
                      style: SpTypography.labelSm.copyWith(
                        color: _kMuted,
                      ),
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

class _TaskChip extends StatelessWidget {
  const _TaskChip({required this.kind});

  final CareTaskKind kind;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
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
            isWater ? l10n.needsWater : l10n.fertilize,
            style: SpTypography.labelSm.copyWith(
              color: isWater ? _kGreenDark : _kTanFg,
            ),
          ),
        ],
      ),
    );
  }
}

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
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: done ? _kGreenDark : _kDoneBg,
          border: Border.all(
            color: done ? _kGreenDark : _kDoneBorder,
          ),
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
            child: Icon(
              Icons.eco_outlined,
              size: 20,
              color: _kMuted,
            ),
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// AI Doctor teaser
// -----------------------------------------------------------------------------

class _DoctorTeaser extends StatelessWidget {
  const _DoctorTeaser({
    required this.onScan,
    required this.onHelp,
  });

  final VoidCallback? onScan;
  final VoidCallback onHelp;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: SpColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _kCardBorder),
          boxShadow: _kCardShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _PillChip(
                  icon: Icons.auto_awesome,
                  label: l10n.smartTelemetry,
                ),
                const Spacer(),
                const Icon(
                  Icons.verified,
                  size: 13,
                  color: _kGreenMid,
                ),
                const SizedBox(width: 4),
                Text(
                  l10n.accuracyLabel,
                  style: SpTypography.labelSm.copyWith(
                    color: _kGreenMid,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              l10n.plantFeelingSick,
              style: SpTypography.titleMd.copyWith(
                fontWeight: FontWeight.w700,
                height: 1.25,
                color: _kInk,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.aiDoctorDescription,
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
                      borderRadius: BorderRadius.circular(999),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x331E4D36),
                          offset: Offset(0, 2),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                    child: Material(
                      color: _kGreenDark,
                      borderRadius: BorderRadius.circular(999),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(999),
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
                                l10n.scanMyPlant,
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

// -----------------------------------------------------------------------------
// Recommended plants
// -----------------------------------------------------------------------------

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
                        l10n.recommendedForHome,
                        style: SpTypography.titleMd.copyWith(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.2,
                          color: _kInk,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.handpickedPlants,
                        style: SpTypography.labelMd.copyWith(
                          fontWeight: FontWeight.w500,
                          color: _kMuted,
                        ),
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
                        l10n.seeAll,
                        style: SpTypography.labelMd.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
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
              itemBuilder: (context, index) {
                final plant = plants[index];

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
          _kAmberFg,
          l10n.brightLight,
        ),
      PlantBadge.petFriendly => (
          Icons.pets,
          _kGreenMid,
          l10n.petFriendly,
        ),
      PlantBadge.patioReady => (
          Icons.deck,
          _kPatioFg,
          l10n.patioReady,
        ),
    };

    return SizedBox(
      width: 208,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: SpColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(16),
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
                PositionedDirectional(
                  top: 8,
                  start: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.95),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: _kCardBorder),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          badgeIcon,
                          size: 12,
                          color: badgeColor,
                        ),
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
                PositionedDirectional(
                  top: 8,
                  end: 8,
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
                const Icon(
                  Icons.star,
                  size: 13,
                  color: _kAmberStar,
                ),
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
                  style: SpTypography.labelSm.copyWith(
                    color: _kMuted,
                  ),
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
                      child: const Icon(
                        Icons.add,
                        size: 18,
                        color: Colors.white,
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

// -----------------------------------------------------------------------------
// Garden services
// -----------------------------------------------------------------------------

class _ServicesBanner extends StatelessWidget {
  const _ServicesBanner({required this.onExplore});

  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: SpColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(16),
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
                  child: const Icon(
                    Icons.yard,
                    size: 24,
                    color: _kGreenDark,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: _kPageBg,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: _kCardBorder),
                  ),
                  child: Text(
                    l10n.certifiedPros,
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
              l10n.professionalGardenCare,
              style: SpTypography.titleMd.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: _kInk,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.gardenServicesDescription,
              style: SpTypography.bodyMd.copyWith(
                fontSize: 13,
                height: 1.45,
                color: _kBody,
              ),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: _MintPillButton(
                key: const Key('explore-services'),
                label: l10n.exploreServices,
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
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: SpTypography.labelMd.copyWith(
                    color: _kGreenDark,
                  ),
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

// -----------------------------------------------------------------------------
// Seasonal tip
// -----------------------------------------------------------------------------

class _SeasonalTip extends StatelessWidget {
  const _SeasonalTip();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: SpColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(16),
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
              child: const Icon(
                Icons.lightbulb,
                size: 20,
                color: _kGreenDark,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          l10n.seasonalTip,
                          style: SpTypography.labelSm.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.1,
                            color: _kGreenDark,
                          ),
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
                      Flexible(
                        child: Text(
                          l10n.springAwakening,
                          style: SpTypography.labelSm.copyWith(
                            color: _kMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.seasonalTipDescription,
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
