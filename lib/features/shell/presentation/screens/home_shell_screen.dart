import 'package:flutter/material.dart';

import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/sp_bottom_nav_bar.dart';
import '../../../../l10n/generated/app_localizations.dart';

import '../../../home/presentation/screens/home_screen.dart';
import '../../../prifile/profile_screen.dart';
import '../../../ai_doctor/ai_doctor.dart';
import '../../../store/presentation/screens/store_screen.dart';
import '../../../my_garden/my_garden_screen.dart';

/// Main application shell.
///
/// Keeps all five feature screens alive using IndexedStack.
/// Supports mobile navigation and a desktop sidebar.
class HomeShellScreen extends StatefulWidget {
  const HomeShellScreen({super.key});

  @override
  State<HomeShellScreen> createState() => _HomeShellScreenState();
}

class _HomeShellScreenState extends State<HomeShellScreen> {
  int _currentIndex = 0;

  static const double _webBreakpoint = 800;
  static const double _sidebarWidth = 250;

  void _onDestinationTap(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  void _openAiDoctor() {
    _onDestinationTap(2);
  }

  /// Opens the Store tab from Home or another feature.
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
      ),
      StoreScreen(
        onOpenAiDoctor: _openAiDoctor,
      ),
      const AiDoctorScreen(),
      const MyGardenScreen(),
      const ProfileScreen(),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWideScreen = constraints.maxWidth >= _webBreakpoint;

        // Mobile and tablet layout.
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
            ),
          );
        }

        // Desktop and web layout.
        return Scaffold(
          backgroundColor: colors.surface,
          body: SafeArea(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: _sidebarWidth,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.surfaceContainer,
                      border: BorderDirectional(
                        end: BorderSide(
                          color: colors.outlineVariant,
                          width: 1,
                        ),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsetsDirectional.fromSTEB(
                            24,
                            28,
                            16,
                            32,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.eco,
                                size: 32,
                                color: colors.primary,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  l10n.appName,
                                  style: SpTypography.titleMd.copyWith(
                                    color: colors.onSurface,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        for (var i = 0; i < destinations.length; i++)
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            child: ListTile(
                              selected: _currentIndex == i,
                              leading: Icon(destinations[i].icon),
                              title: Text(destinations[i].title),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              selectedTileColor: colors.primaryContainer,
                              selectedColor: colors.onPrimaryContainer,
                              onTap: () => _onDestinationTap(i),
                            ),
                          ),
                        const Spacer(),
                        Padding(
                          padding: const EdgeInsets.all(20),
                          child: Text(
                            l10n.yourPlantsHealthier,
                            style: SpTypography.bodyMd.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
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
          ),
        );
      },
    );
  }
}
