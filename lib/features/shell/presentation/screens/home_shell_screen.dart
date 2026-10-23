import 'package:flutter/material.dart';

import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/sp_bottom_nav_bar.dart';
import '../../../home/presentation/screens/home_screen.dart';
import '../../../prifile/profile_screen.dart';
import '../../../ai_doctor/ai_doctor.dart';

/// App shell that owns the bottom navigation bar.
class HomeShellScreen extends StatefulWidget {
  const HomeShellScreen({super.key});

  @override
  State<HomeShellScreen> createState() => _HomeShellScreenState();
}

class _HomeShellScreenState extends State<HomeShellScreen> {
  int _currentIndex = 0;

  void _onDestinationTap(int index) {
    setState(() => _currentIndex = index);
  }

  /// Opens the AI Doctor tab from the Home dashboard.
  void _openAiDoctor() {
    _onDestinationTap(2);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,
      extendBody: true,
      body: IndexedStack(
        index: _currentIndex,
        children: [
          HomeScreen(onOpenAiDoctor: _openAiDoctor),
          const _TabPlaceholder(
            title: 'Store',
            icon: Icons.shopping_bag_outlined,
          ),
          const AiDoctorScreen(),
          const _TabPlaceholder(
            title: 'My Garden',
            icon: Icons.eco_outlined,
          ),
          const ProfileScreen(),
        ],
      ),
      bottomNavigationBar: SpBottomNavBar(
        selectedIndex: _currentIndex,
        onTap: _onDestinationTap,
      ),
    );
  }
}

/// Placeholder for a tab that is not implemented yet.
class _TabPlaceholder extends StatelessWidget {
  const _TabPlaceholder({
    required this.title,
    required this.icon,
  });

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return ColoredBox(
      color: colors.surface,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: colors.primaryContainer,
              child: Icon(
                icon,
                size: 26,
                color: colors.primary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              '$title - coming from its own feature module',
              textAlign: TextAlign.center,
              style: SpTypography.titleMd.copyWith(
                color: colors.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
