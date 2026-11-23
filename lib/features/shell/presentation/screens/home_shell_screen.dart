import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/sp_bottom_nav_bar.dart';
import '../../../../core/widgets/sp_brand_mark.dart';
import '../../../../core/widgets/sp_tatreez.dart';
import '../../../../l10n/generated/app_localizations.dart';

import '../../../ai_doctor/ai_doctor.dart';
import '../../../home/presentation/screens/home_screen.dart';
import '../../../my_garden/my_garden_screen.dart';
import '../../../profile/profile_screen.dart';
import '../../../store/presentation/screens/store_screen.dart';
import '../../../ai_assistant/ai_assistant.dart';
import '../../application/shell_tab_provider.dart';

class HomeShellScreen extends ConsumerWidget {
  const HomeShellScreen({super.key});

  static const double _webBreakpoint = 800;
  static const double _sidebarWidth = 264;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final currentIndex = ref.watch(shellTabProvider);
    final tabs = ref.read(shellTabProvider.notifier);
    void onDestinationTap(int index) => tabs.go(index);

    final destinations = [
      (title: l10n.home, icon: Icons.home_outlined),
      (title: l10n.store, icon: Icons.shopping_bag_outlined),
      (title: l10n.aiDoctor, icon: Icons.document_scanner_outlined),
      (title: l10n.garden, icon: Icons.eco_outlined),
      (title: l10n.profile, icon: Icons.person_outline),
    ];

    final pages = [
      HomeScreen(
        onOpenAiDoctor: () => tabs.go(ShellTab.doctor),
        onOpenStore: () => tabs.go(ShellTab.store),
        onOpenProfile: () => tabs.go(ShellTab.profile),
      ),
      StoreScreen(
        onOpenAiDoctor: () => tabs.go(ShellTab.doctor),
        onOpenProfile: () => tabs.go(ShellTab.profile),
      ),
      const AiDoctorScreen(),
      const MyGardenScreen(),
      const ProfileScreen(),
    ];

    // The AI assistant is on every tab except the AI doctor (which is a
    // chat itself). On the store it sits above the cart bar.
    final Widget? aiButton =
        currentIndex == ShellTab.doctor ? null : const AiAskButton();
    final double aiLift = currentIndex == ShellTab.store ? 84 : 0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWideScreen = constraints.maxWidth >= _webBreakpoint;

        if (!isWideScreen) {
          return Scaffold(
            backgroundColor: SpPal.paper,
            extendBody: true,
            floatingActionButton: aiButton,
            floatingActionButtonLocation: _LiftedFabLocation(aiLift),
            body: IndexedStack(
              index: currentIndex,
              children: pages,
            ),
            bottomNavigationBar: SpBottomNavBar(
              selectedIndex: currentIndex,
              onTap: onDestinationTap,
              labels: [for (final d in destinations) d.title],
            ),
          );
        }

        return Scaffold(
          backgroundColor: SpPal.paper,
          floatingActionButton: aiButton,
          floatingActionButtonLocation: _LiftedFabLocation(aiLift),
          body: SafeArea(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  key: const Key('shell-sidebar'),
                  width: _sidebarWidth,
                  child: Material(
                    color: SpPal.card,
                    child: DecoratedBox(
                      decoration: const BoxDecoration(
                        border: BorderDirectional(
                          end: BorderSide(color: kSpLine),
                        ),
                      ),
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(14, 24, 14, 18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                              child: Align(
                                alignment: AlignmentDirectional.centerStart,
                                child: SpBrandMark(height: 44),
                              ),
                            ),
                            const SizedBox(height: 16),
                            const SpTatreezBand.subtle(cell: 2),
                            const SizedBox(height: 18),
                            for (var i = 0; i < destinations.length; i++)
                              _SidebarDestinationTile(
                                icon: destinations[i].icon,
                                title: destinations[i].title,
                                selected: currentIndex == i,
                                onTap: () => onDestinationTap(i),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: ColoredBox(
                    color: SpPal.paper,
                    child: IndexedStack(
                      index: currentIndex,
                      children: pages,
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

class _SidebarDestinationTile extends StatelessWidget {
  const _SidebarDestinationTile({
    required this.icon,
    required this.title,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: selected ? SpPal.green : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: selected ? SpPal.ink : Colors.transparent,
                width: 1.3,
              ),
              boxShadow: selected ? spHardShadow(context, 3) : null,
            ),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOut,
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: selected ? SpPal.card : SpPal.stone,
                    shape: BoxShape.circle,
                    border: Border.all(color: kSpLine),
                  ),
                  child: Icon(
                    icon,
                    size: 18,
                    color: selected ? SpPal.green : SpPal.ink,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SpTypography.bodyMd.copyWith(
                      color: selected ? Colors.white : SpPal.ink,
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    ),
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

/// End-aligned floating button, raised by [lift] (to clear the cart bar).
class _LiftedFabLocation extends FloatingActionButtonLocation {
  const _LiftedFabLocation(this.lift);

  final double lift;

  @override
  Offset getOffset(ScaffoldPrelayoutGeometry geometry) {
    final o = FloatingActionButtonLocation.endFloat.getOffset(geometry);
    return Offset(o.dx, o.dy - lift);
  }
}
