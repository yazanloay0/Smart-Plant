import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/sp_bottom_nav_bar.dart';
<<<<<<< Updated upstream
=======
import '../../../../core/widgets/sp_brand_mark.dart';
import '../../../../l10n/generated/app_localizations.dart';

>>>>>>> Stashed changes
import '../../../home/presentation/screens/home_screen.dart';

<<<<<<< Updated upstream
/// App shell that owns the bottom navigation bar (home-mock, bottom section).
///
/// Tab bodies are delivered by their own feature modules. The Home tab is
/// REAL since v1.9 - [HomeScreen] renders the full dashboard - while the
/// other four tabs keep honest placeholders until their modules land.
///
/// Tab switching is deliberately local state + [IndexedStack]: it keeps every
/// tab's state alive for free and avoids go_router `StatefulShellRoute`
/// complexity while there are no real tab routes to deep-link into yet.
=======
>>>>>>> Stashed changes
class HomeShellScreen extends StatefulWidget {
  const HomeShellScreen({super.key});

  @override
  State<HomeShellScreen> createState() => _HomeShellScreenState();
}

class _HomeShellScreenState extends State<HomeShellScreen> {
  int _currentIndex = 0;

<<<<<<< Updated upstream
  void _onDestinationTap(int index) => setState(() => _currentIndex = index);

  /// Cross-tab wire: the dashboard's "Scan My Plant" CTA lands the user on
  /// the AI Doctor tab (destination index 2 in [SpBottomNavBar.destinations]).
  void _openAiDoctor() => _onDestinationTap(2);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SpColors.surface,
      // Let tab content scroll behind the floating bar - required for the
      // inset "floating sheet" look from the mock.
      extendBody: true,
      body: IndexedStack(
        index: _currentIndex,
        children: [
          // Tab 0 - Home: the real dashboard feature module.
          HomeScreen(onOpenAiDoctor: _openAiDoctor),
          const _TabPlaceholder(
            title: 'Store',
            icon: Icons.shopping_bag_outlined,
=======
  static const double _webBreakpoint = 800;
  static const double _sidebarWidth = 264;

  void _onDestinationTap(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  void _openAiDoctor() {
    _onDestinationTap(2);
  }

  void _openStore() {
    _onDestinationTap(1);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;

    final destinations = [
      (title: l10n.home, icon: Icons.home_outlined),
      (title: l10n.store, icon: Icons.shopping_bag_outlined),
      (title: l10n.aiDoctor, icon: Icons.document_scanner_outlined),
      (title: l10n.garden, icon: Icons.eco_outlined),
      (title: l10n.profile, icon: Icons.person_outline),
    ];

    final pages = [
      HomeScreen(
        onOpenAiDoctor: _openAiDoctor,
        onOpenStore: _openStore,
        onOpenProfile: () => _onDestinationTap(4),
      ),
      StoreScreen(
        onOpenAiDoctor: _openAiDoctor,
        onOpenProfile: () => _onDestinationTap(4),
      ),
      const AiDoctorScreen(),
      const MyGardenScreen(),
      const ProfileScreen(),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWideScreen = constraints.maxWidth >= _webBreakpoint;

        if (!isWideScreen) {
          return Scaffold(
            backgroundColor: colors.surface,
            extendBody: true,
            body: IndexedStack(
              index: _currentIndex,
              children: pages,
            ),
            bottomNavigationBar: SpBottomNavBar(
              selectedIndex: _currentIndex,
              onTap: _onDestinationTap,
              labels: [for (final d in destinations) d.title],
            ),
          );
        }

        return Scaffold(
          backgroundColor: colors.surface,
          body: SafeArea(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: _sidebarWidth,
                  child: Material(
                    color: SpColors.surfaceContainerLow,
                    child: DecoratedBox(
                      decoration: const BoxDecoration(
                        border: BorderDirectional(
                          end: BorderSide(color: SpColors.hairline),
                        ),
                      ),
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(14, 24, 14, 18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                              child: Row(
                                children: [
                                  const SpBrandMark(size: 44, radius: 14),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      l10n.appName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: SpTypography.titleMd.copyWith(
                                        color: SpColors.onSurface,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 26),
                            for (var i = 0; i < destinations.length; i++)
                              _SidebarDestinationTile(
                                icon: destinations[i].icon,
                                title: destinations[i].title,
                                selected: _currentIndex == i,
                                onTap: () => _onDestinationTap(i),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: ColoredBox(
                    color: colors.surface,
                    child: IndexedStack(
                      index: _currentIndex,
                      children: pages,
                    ),
                  ),
                ),
              ],
            ),
>>>>>>> Stashed changes
          ),
          const _TabPlaceholder(
            title: 'AI Doctor',
            icon: Icons.document_scanner,
          ),
          const _TabPlaceholder(
            title: 'My Garden',
            icon: Icons.eco_outlined,
          ),
          const _TabPlaceholder(
            title: 'Profile',
            icon: Icons.person_outline,
          ),
        ],
      ),
      bottomNavigationBar: SpBottomNavBar(
        selectedIndex: _currentIndex,
        onTap: _onDestinationTap,
      ),
    );
  }
}

/// Honest stand-in for a tab body that its own feature module will ship.
class _TabPlaceholder extends StatelessWidget {
  const _TabPlaceholder({required this.title, required this.icon});

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: SpColors.secondaryContainer,
            child: Icon(icon, size: 26, color: SpColors.primary),
          ),
          const SizedBox(height: 16),
          Text(
            '$title - coming from its own feature module',
            textAlign: TextAlign.center,
            style: SpTypography.titleMd.copyWith(color: SpColors.onSurface),
          ),
        ],
      ),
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
              color: selected ? SpColors.primaryFixed : Colors.transparent,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected
                    ? SpColors.primary.withValues(alpha: 0.16)
                    : Colors.transparent,
              ),
            ),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOut,
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: selected
                        ? SpColors.surfaceContainerLowest
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    icon,
                    size: 19,
                    color:
                        selected ? SpColors.primary : SpColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SpTypography.bodyMd.copyWith(
                      color: selected
                          ? SpColors.primary
                          : SpColors.onSurfaceVariant,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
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
