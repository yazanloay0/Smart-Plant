import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/sp_bottom_nav_bar.dart';
import '../../../../core/widgets/sp_tatreez.dart';
import '../../../../l10n/generated/app_localizations.dart';

import '../../../ai_doctor/ai_doctor.dart';
import '../../../home/presentation/screens/home_screen.dart';
import '../../../my_garden/my_garden_screen.dart';
import '../../../profile/profile_screen.dart';
import '../../../store/presentation/screens/store_screen.dart';
import '../../../ai_assistant/ai_assistant.dart';
import '../../application/shell_tab_provider.dart';
import '../shell_frame.dart';
import '../top_actions.dart';

/// The My garden tab sits on a faint green paper.
const Color _kGardenPaper = Color(0xFFF0F0E1);

class HomeShellScreen extends ConsumerWidget {
  const HomeShellScreen({super.key});

  static const double _webBreakpoint = kShellWideBreakpoint;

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
      // These tabs have no header buttons of their own, so they get the
      // top bar (notifications, orders, cart, profile).
      const _WithTopBar(child: AiDoctorScreen()),
      const _WithTopBar(child: MyGardenScreen()),
      const _WithTopBar(child: ProfileScreen()),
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
          // The page stops at the top of the bottom bar instead of scrolling
          // behind it, so the floating bar never covers a page's content or
          // its bottom buttons. The colour matches the open tab's paper so
          // the strip around the bar stays seamless.
          return Scaffold(
            backgroundColor:
                currentIndex == ShellTab.garden ? _kGardenPaper : SpPal.paper,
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
                ShellSidebar(
                  selected: currentIndex,
                  onTap: onDestinationTap,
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

class _WithTopBar extends StatelessWidget {
  const _WithTopBar({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          const SafeArea(
            bottom: false,
            child: SpTopActionsBar(showLanguage: false),
          ),
          Expanded(child: child),
        ],
      );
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
