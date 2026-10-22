import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/sp_bottom_nav_bar.dart';
import '../../../prifile/profile_screen.dart';
import '../../../ai_doctor/ai_doctor.dart';

/// App shell that owns the bottom navigation bar (home-mock, bottom section).
///
/// Per the architecture blueprint, every tab body is delivered by its own
/// feature module (`home`, `store`, `ai_doctor`, `garden`, `profile`). Until
/// each module lands, the shell renders an honest placeholder — only the
/// navigation chrome itself is production code today.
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

  static const List<({String title, IconData icon})> _tabs = [
    (title: 'Home', icon: Icons.home_outlined),
    (title: 'Store', icon: Icons.shopping_bag_outlined),
    (title: 'AI Doctor', icon: Icons.document_scanner),
    (title: 'My Garden', icon: Icons.eco_outlined),
    (title: 'Profile', icon: Icons.person_outline),
  ];

  void _onDestinationTap(int index) => setState(() => _currentIndex = index);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SpColors.surface,
      // Let tab content scroll behind the floating bar — required for the
      // inset "floating sheet" look from the mock.
      extendBody: true,
      body: IndexedStack(
        index: _currentIndex,
        children: [
          for (var i = 0; i < _tabs.length; i++)
            if (i == 2)
              const AiDoctorScreen()
            else if (i == 4)
              const ProfileScreen()
            else
              _TabPlaceholder(
                title: _tabs[i].title,
                icon: _tabs[i].icon,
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
            '$title — coming from its own feature module',
            textAlign: TextAlign.center,
            style: SpTypography.titleMd.copyWith(color: SpColors.onSurface),
          ),
        ],
      ),
    );
  }
}
