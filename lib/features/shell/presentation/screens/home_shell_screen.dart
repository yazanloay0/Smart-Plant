import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/sp_bottom_nav_bar.dart';
import '../../../../core/widgets/sp_tatreez.dart';

import '../../../ai_doctor/ai_doctor_screen.dart';
import '../../../home/presentation/screens/home_screen.dart';
import '../../../my_garden/my_garden_screen.dart';
import '../../../profile/profile_screen.dart';
import '../../../store/presentation/screens/store_screen.dart';
import '../../../ai_assistant/ai_assistant.dart';
import '../../application/shell_tab_provider.dart';
import '../shell_frame.dart';
import '../top_actions.dart';

final _aiFabShown = ValueNotifier<bool>(true);

bool _onScroll(UserScrollNotification n) {
  if (n.metrics.axis == Axis.vertical) {
    if (n.direction == ScrollDirection.reverse) _aiFabShown.value = false;
    if (n.direction == ScrollDirection.forward) _aiFabShown.value = true;
  }
  return false;
}

/// The My garden tab sits on a faint green paper.
const Color _kGardenPaper = Color(0xFFF0F0E1);

class HomeShellScreen extends ConsumerWidget {
  const HomeShellScreen({super.key});

  static const double _webBreakpoint = kShellWideBreakpoint;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentIndex = ref.watch(shellTabProvider);
    final tabs = ref.read(shellTabProvider.notifier);
    void onDestinationTap(int index) {
      _aiFabShown.value = true;
      tabs.go(index);
    }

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
      const _WithTopBar(child: AiDoctorScreen()),
      const _WithTopBar(child: MyGardenScreen()),
      const _WithTopBar(child: ProfileScreen()),
    ];

    final Widget? aiButton =
        currentIndex == ShellTab.doctor ? null : const _HidingAiButton();
    final double aiLift = currentIndex == ShellTab.store ? 84 : 0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWideScreen = constraints.maxWidth >= _webBreakpoint;

        if (!isWideScreen) {
          final ar = Localizations.localeOf(context).languageCode == 'ar';
          // Short names, so none is cut off on a narrow phone.
          final navLabels = ar
              ? const ['الرئيسية', 'المتجر', 'الطبيب', 'حديقتي', 'حسابي']
              : const ['Home', 'Store', 'Doctor', 'Garden', 'Profile'];
          return Scaffold(
            backgroundColor:
                currentIndex == ShellTab.garden ? _kGardenPaper : SpPal.paper,
            floatingActionButton: aiButton,
            floatingActionButtonLocation: _LiftedFabLocation(aiLift),
            body: NotificationListener<UserScrollNotification>(
              onNotification: _onScroll,
              child: IndexedStack(
                index: currentIndex,
                children: pages,
              ),
            ),
            bottomNavigationBar: SpBottomNavBar(
              selectedIndex: currentIndex,
              onTap: onDestinationTap,
              labels: navLabels,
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
                    child: NotificationListener<UserScrollNotification>(
                      onNotification: _onScroll,
                      child: IndexedStack(
                        index: currentIndex,
                        children: pages,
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

class _HidingAiButton extends StatelessWidget {
  const _HidingAiButton();

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
        valueListenable: _aiFabShown,
        builder: (context, shown, child) => IgnorePointer(
          ignoring: !shown,
          child: AnimatedSlide(
            offset: shown ? Offset.zero : const Offset(0, 1.6),
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            child: AnimatedOpacity(
              opacity: shown ? 1 : 0,
              duration: const Duration(milliseconds: 180),
              child: child,
            ),
          ),
        ),
        child: const AiAskButton(),
      );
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
