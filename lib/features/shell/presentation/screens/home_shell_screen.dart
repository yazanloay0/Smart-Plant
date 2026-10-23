import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/sp_bottom_nav_bar.dart';
import '../../../home/presentation/screens/home_screen.dart';
import '../../../store/presentation/screens/store_screen.dart';

/// App shell that owns the bottom navigation bar (home-mock, bottom section).
///
/// Tab bodies are delivered by their own feature modules. Home is REAL since
/// v1.9 and Store since v1.10 - the other three tabs keep honest placeholders
/// until their modules land.
///
/// Tab switching is deliberately local state + [IndexedStack]: it keeps every
/// tab's state alive for free and avoids go_router `StatefulShellRoute`
/// complexity while there are no real tab routes to deep-link into yet.
class HomeShellScreen extends StatefulWidget {
  const HomeShellScreen({super.key});

  @override
  State<HomeShellScreen> createState() => _HomeShellScreenState();
}

class _HomeShellScreenState extends State<HomeShellScreen> {
  int _currentIndex = 0;

  void _onDestinationTap(int index) => setState(() => _currentIndex = index);

  /// Cross-tab wire: the dashboard's "Scan My Plant" CTA lands the user on
  /// the AI Doctor tab (destination index 2 in [SpBottomNavBar.destinations]).
  void _openAiDoctor() => _onDestinationTap(2);

  /// Cross-tab wire for the home screen's "See All" + header cart button:
  /// both land on the Store tab (destination index 1).
  void _openStore() => _onDestinationTap(1);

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
          HomeScreen(
            onOpenAiDoctor: _openAiDoctor,
            onOpenStore: _openStore,
          ),
          // Tab 1 - Store: the real marketplace feature module.
          StoreScreen(onOpenAiDoctor: _openAiDoctor),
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
