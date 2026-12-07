import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/session/session_provider.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/sp_brand_mark.dart';
import '../../../core/widgets/sp_sub_page.dart';
import '../../../core/widgets/sp_tatreez.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../application/shell_tab_provider.dart';
import 'top_actions.dart';
import '../../../core/widgets/sp_motion.dart';

/// Wide screens show the side menu from this width up.
const double kShellWideBreakpoint = 800;
const double kShellSidebarWidth = 300;

/// The app's side menu on wide screens: logo, then Home, Store, Plant
/// doctor, My garden and Profile.
class ShellSidebar extends StatelessWidget {
  const ShellSidebar({super.key, required this.selected, required this.onTap});

  /// Highlighted tab (-1 for none).
  final int selected;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final destinations = [
      (title: l10n.home, icon: Icons.home_outlined),
      (title: l10n.store, icon: Icons.shopping_bag_outlined),
      (title: l10n.aiDoctor, icon: Icons.document_scanner_outlined),
      (title: l10n.garden, icon: Icons.eco_outlined),
      (title: l10n.profile, icon: Icons.person_outline),
    ];
    return SizedBox(
      key: const Key('shell-sidebar'),
      width: kShellSidebarWidth,
      child: Material(
        color: SpPal.card,
        child: DecoratedBox(
          decoration: const BoxDecoration(
            border: BorderDirectional(end: BorderSide(color: kSpLine)),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(14, 24, 14, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: SpBrandMark(height: 52),
                  ),
                ),
                const SizedBox(height: 16),
                const SpTatreezBand.subtle(cell: 2),
                const SizedBox(height: 18),
                _SidebarMenu(
                  destinations: [
                    for (final d in destinations)
                      (title: d.title, icon: d.icon),
                  ],
                  selected: selected,
                  onTap: onTap,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A page opened on top of the app (a product, a company, the cart, my
/// orders...) that keeps the side menu on wide screens, with [tab] lit up.
/// Tapping the menu goes back to that tab of the app. Staff (admin,
/// companies, engineers, couriers) have their own menu, so they get the
/// page alone.
class ShellFrame extends ConsumerWidget {
  const ShellFrame({super.key, required this.child, this.tab = -1});

  final Widget child;

  /// The menu item this page belongs to (ShellTab), -1 for none.
  final int tab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = ref.watch(sessionProvider).role;
    if (role != SessionRole.customer) return child;
    // Every page gets the top bar (notifications, orders, cart, profile).
    final page = Column(
      children: [
        const SpTopActionsBar(),
        Expanded(child: SpShellBarScope(child: child)),
      ],
    );
    return LayoutBuilder(builder: (context, c) {
      if (c.maxWidth < kShellWideBreakpoint) {
        return Material(
          color: SpPal.paper,
          child: SafeArea(bottom: false, child: page),
        );
      }
      return Scaffold(
        backgroundColor: SpPal.paper,
        body: SafeArea(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ShellSidebar(
                selected: tab,
                onTap: (i) {
                  ref.read(shellTabProvider.notifier).go(i);
                  context.go(AppRoutes.home);
                },
              ),
              Expanded(child: page),
            ],
          ),
        ),
      );
    });
  }
}

/// Height of one side-menu row, and the gap under it.
const double _kRow = 62;
const double _kGap = 8;

/// The side-menu rows with one green highlight that slides (with a little
/// overshoot) to the open page, instead of each row lighting up on its own.
class _SidebarMenu extends StatelessWidget {
  const _SidebarMenu({
    required this.destinations,
    required this.selected,
    required this.onTap,
  });

  final List<({String title, IconData icon})> destinations;
  final int selected;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final on = selected >= 0 && selected < destinations.length;
    return SizedBox(
      height: destinations.length * (_kRow + _kGap),
      child: Stack(
        children: [
          AnimatedPositionedDirectional(
            duration: const Duration(milliseconds: 520),
            curve: Curves.easeOutBack,
            top: (on ? selected : 0) * (_kRow + _kGap),
            start: 0,
            end: 0,
            height: _kRow,
            child: AnimatedOpacity(
              opacity: on ? 1 : 0,
              duration: const Duration(milliseconds: 200),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  gradient: const LinearGradient(
                    begin: AlignmentDirectional.centerStart,
                    end: AlignmentDirectional.centerEnd,
                    colors: [SpPal.green, Color(0xFF3F8A55)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: SpPal.green.withValues(alpha: 0.35),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
              ),
            ),
          ),
          for (var i = 0; i < destinations.length; i++)
            PositionedDirectional(
              top: i * (_kRow + _kGap),
              start: 0,
              end: 0,
              height: _kRow,
              child: _SidebarTile(
                icon: destinations[i].icon,
                title: destinations[i].title,
                selected: selected == i,
                onTap: () => onTap(i),
              ),
            ),
        ],
      ),
    );
  }
}

/// One side-menu row. Under the mouse it tints, slides a little inward and
/// its icon turns; the open one has white text and its icon jumps.
class _SidebarTile extends StatefulWidget {
  const _SidebarTile({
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
  State<_SidebarTile> createState() => _SidebarTileState();
}

class _SidebarTileState extends State<_SidebarTile> {
  bool _hover = false;
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final selected = widget.selected;
    final hot = _hover && !selected;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() {
        _hover = false;
        _down = false;
      }),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _down = true),
        onTapCancel: () => setState(() => _down = false),
        onTapUp: (_) => setState(() => _down = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _down ? 0.96 : 1,
          duration: Duration(milliseconds: _down ? 80 : 400),
          curve: _down ? Curves.easeOut : Curves.elasticOut,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: hot
                  ? SpPal.green.withValues(alpha: 0.08)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  width: hot ? 12 : 8,
                ),
                AnimatedRotation(
                  turns: hot ? -0.04 : 0,
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOutBack,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOutCubic,
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: selected
                          ? Colors.white
                          : hot
                              ? SpPal.green
                              : SpPal.stone,
                      borderRadius:
                          BorderRadius.circular(selected || hot ? 14 : 21),
                    ),
                    child: SpSelectBounce(
                      selected: selected,
                      child: Icon(
                        widget.icon,
                        size: 22,
                        color: selected
                            ? SpPal.green
                            : hot
                                ? Colors.white
                                : SpPal.ink,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 220),
                    style: SpTypography.titleMd.copyWith(
                      fontSize: 17,
                      color: selected
                          ? Colors.white
                          : hot
                              ? SpPal.green
                              : SpPal.ink,
                      fontWeight:
                          selected || hot ? FontWeight.w800 : FontWeight.w600,
                    ),
                    child: Text(
                      widget.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                // A small arrow slides in under the mouse.
                AnimatedOpacity(
                  opacity: hot ? 1 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: AnimatedSlide(
                    offset: Offset(hot ? 0 : -0.6, 0),
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOutBack,
                    child: Icon(
                      Directionality.of(context) == TextDirection.rtl
                          ? Icons.chevron_left
                          : Icons.chevron_right,
                      color: SpPal.green,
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
