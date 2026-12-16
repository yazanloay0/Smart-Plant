import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_typography.dart';
import 'sp_brand_mark.dart';
import 'sp_image.dart';
import 'sp_language_button.dart';
import 'sp_tatreez.dart';
import '../../features/auth/presentation/change_password.dart';
import 'sp_motion.dart';

/// One page of a staff dashboard (admin, engineer, courier, company).
class StaffSection {
  const StaffSection({
    required this.icon,
    required this.label,
    required this.builder,
    this.badge = 0,
    this.action,
    this.keyName,
  });

  final IconData icon;
  final String label;

  /// The page body (it scrolls inside the shell).
  final WidgetBuilder builder;

  /// Red count next to the label (things waiting for this person).
  final int badge;

  /// Button shown next to the page title ("Add product"...).
  final Widget? action;

  /// For tests and automation: `staff-nav-<keyName>`.
  final String? keyName;
}

/// A shortcut in the staff top bar (messages, questions, orders...), with
/// a red count when something waits.
class StaffTopAction {
  const StaffTopAction({
    required this.icon,
    required this.label,
    this.onTap,
    this.section,
    this.badge = 0,
    this.keyName,
    this.primary = false,
  }) : assert(onTap != null || section != null);

  /// The main thing to do (a filled button at the end of the bar).
  final bool primary;

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  /// Or: the keyName of a section to open.
  final String? section;
  final int badge;

  /// For tests and automation: `staff-top-<keyName>`.
  final String? keyName;
}

/// Deep green of the staff headers (a shade darker than the buttons, so
/// white text and the tatreez stitches read well on it).
const Color _kHeader = Color(0xFF24543A);

/// The same frame for every staff role, in the app's own look (paper
/// background, green header with a tatreez band, flat hairline cards):
/// on wide screens a sidebar with the sections; on phones a green header
/// and the floating bottom bar the customer app uses (or a row of pills
/// when there are many sections).
class StaffShell extends StatefulWidget {
  const StaffShell({
    super.key,
    required this.roleLabel,
    required this.userName,
    required this.sections,
    required this.onLogout,
    this.subtitle,
    this.index,
    this.onSelect,
    this.photo,
    this.topActions = const [],
    this.maxContentWidth = 1800,
  });

  /// Logo or photo for the header circle ('/uploads/...', an asset...);
  /// initials when null.
  final String? photo;

  /// Shortcuts always in reach: a bar over every page (wide screens) or a
  /// row in the header (phones).
  final List<StaffTopAction> topActions;

  /// How wide the pages may grow (pass a big number to fill the screen).
  final double maxContentWidth;

  /// "Engineer", "Delivery", "Admin"...
  final String roleLabel;
  final String userName;

  /// Under the name: city, vehicle, specialty...
  final String? subtitle;
  final List<StaffSection> sections;
  final VoidCallback onLogout;

  /// Controlled selection (the admin keeps it in a provider); when null the
  /// shell keeps it itself.
  final int? index;
  final ValueChanged<int>? onSelect;

  @override
  State<StaffShell> createState() => _StaffShellState();

  /// Opens the section with [keyName] from anywhere inside the shell (a
  /// "go to orders" button on the overview...).
  ///
  /// From a panel or dialog over the shell (outside it in the widget tree)
  /// it uses the shell on screen.
  static void goTo(BuildContext context, String keyName) {
    final shell =
        context.findAncestorStateOfType<_StaffShellState>() ?? _onScreen;
    if (shell == null) return;
    final i = shell.widget.sections.indexWhere((s) => s.keyName == keyName);
    if (i >= 0) shell._go(i);
  }
}

/// The shell showing now (panels and dialogs open over it).
_StaffShellState? _onScreen;

class _StaffShellState extends State<StaffShell> {
  int _own = 0;

  @override
  void initState() {
    super.initState();
    _onScreen = this;
  }

  @override
  void dispose() {
    if (_onScreen == this) _onScreen = null;
    super.dispose();
  }

  int get _current =>
      (widget.index ?? _own).clamp(0, widget.sections.length - 1);

  void _go(int i) {
    if (i != _current) HapticFeedback.selectionClick();
    if (widget.onSelect != null) {
      widget.onSelect!(i);
    } else {
      setState(() => _own = i);
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final section = widget.sections[_current];

    if (wide) {
      return Scaffold(
        backgroundColor: SpPal.paper,
        body: SafeArea(
          child: Row(
            // Full height for both: short pages start at the top.
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: 272,
                child: _Sidebar(
                  shell: widget,
                  current: _current,
                  onSelect: _go,
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (widget.topActions.isNotEmpty) _TopBar(shell: widget),
                    Expanded(
                      child: _Body(
                        section: section,
                        bottom: 40,
                        maxWidth: widget.maxContentWidth,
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

    final useBar = widget.sections.length <= 5;
    return Scaffold(
      backgroundColor: SpPal.paper,
      extendBody: true,
      body: Column(
        children: [
          _PhoneHeader(shell: widget),
          if (!useBar)
            _SectionPills(
              sections: widget.sections,
              current: _current,
              onSelect: _go,
            ),
          Expanded(
            child: _Body(
              section: section,
              bottom: useBar ? 120 : 40,
              maxWidth: widget.maxContentWidth,
            ),
          ),
        ],
      ),
      bottomNavigationBar: useBar
          ? _BottomBar(
              sections: widget.sections,
              current: _current,
              onSelect: _go,
            )
          : null,
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({
    required this.section,
    required this.bottom,
    this.maxWidth = 1800,
  });

  final StaffSection section;
  final double maxWidth;

  /// Room left under the last card (the floating bar sits over it).
  final double bottom;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      key: PageStorageKey<String>('staff-${section.label}'),
      padding: EdgeInsets.fromLTRB(20, 20, 20, bottom),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          section.label,
                          style: SpTypography.headlineLgMobile.copyWith(
                            color: SpPal.ink,
                            fontSize: 24,
                          ),
                        ),
                        const SizedBox(height: 6),
                        // The red stitch under every page title.
                        Container(
                          width: 36,
                          height: 3,
                          decoration: BoxDecoration(
                            color: SpPal.red,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (section.action != null) section.action!,
                ],
              ),
              const SizedBox(height: 20),
              section.builder(context),
            ],
          ),
        ),
      ),
    );
  }
}

/// Initials for the avatar circle.
String _initials(String name) {
  final parts = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((p) => p.isNotEmpty && !p.endsWith('.'))
      .toList();
  if (parts.isEmpty) return '?';
  return parts.take(2).map((p) => p.substring(0, 1)).join().toUpperCase();
}

/// Avatar, name and role, white on the green header.
class _Who extends StatelessWidget {
  const _Who({required this.shell});

  final StaffShell shell;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          key: const Key('staff-photo'),
          width: 48,
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: shell.photo == null ? SpPal.card : Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white24, width: 3),
          ),
          clipBehavior: Clip.antiAlias,
          child: shell.photo == null
              ? Text(
                  _initials(shell.userName),
                  style: SpTypography.labelLg.copyWith(
                    color: _kHeader,
                    fontWeight: FontWeight.w900,
                  ),
                )
              : spImage(
                  shell.photo!,
                  width: 48,
                  height: 48,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Text(
                    _initials(shell.userName),
                    style: SpTypography.labelLg.copyWith(
                      color: _kHeader,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                shell.userName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: SpTypography.labelLg.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 3),
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
                    decoration: BoxDecoration(
                      color: SpPal.red,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      shell.roleLabel,
                      style: SpTypography.labelSm.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  if (shell.subtitle != null) ...[
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        shell.subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: SpTypography.labelSm
                            .copyWith(color: Colors.white70),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The green card with who is signed in, and a tatreez band under it.
class _WhoCard extends StatelessWidget {
  const _WhoCard({required this.shell, this.trailing});

  final StaffShell shell;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: _Who(shell: shell)),
            if (trailing != null) trailing!,
          ],
        ),
        const SizedBox(height: 12),
        SpTatreezBand(
          cell: 2,
          pattern: SpTatreezPattern.diamond,
          tint: Colors.white.withValues(alpha: 0.35),
        ),
      ],
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({
    required this.shell,
    required this.current,
    required this.onSelect,
  });

  final StaffShell shell;
  final int current;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: SpPal.card,
        border: BorderDirectional(end: BorderSide(color: kSpLine)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(18, 18, 18, 14),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: SpBrandMark(height: 40),
            ),
          ),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 12),
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
            decoration: BoxDecoration(
              color: _kHeader,
              borderRadius: BorderRadius.circular(14),
            ),
            child: _WhoCard(shell: shell),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
              children: [
                for (final (i, s) in shell.sections.indexed)
                  _NavTile(
                    section: s,
                    selected: i == current,
                    onTap: () => onSelect(i),
                  ),
              ],
            ),
          ),
          const Divider(height: 1, color: kSpLine),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
            child: Row(
              children: [
                const SpLanguageButton(),
                IconButton(
                  key: const Key('staff-password'),
                  tooltip: ar ? 'تغيير كلمة المرور' : 'Change password',
                  onPressed: () => showChangePassword(context),
                  icon: const Icon(Icons.lock_reset,
                      size: 20, color: SpPal.muted),
                ),
                const Spacer(),
                TextButton.icon(
                  key: const Key('staff-logout'),
                  onPressed: shell.onLogout,
                  icon: const Icon(Icons.logout, size: 18, color: SpPal.red),
                  label: Text(
                    ar ? 'تسجيل الخروج' : 'Sign out',
                    style: SpTypography.labelMd.copyWith(
                      color: SpPal.red,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Sidebar entry, styled like the customer app's sidebar: the open one is a
/// solid green pill with its icon in a paper circle.
class _NavTile extends StatelessWidget {
  const _NavTile({
    required this.section,
    required this.selected,
    required this.onTap,
  });

  final StaffSection section;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: SpPress(
        lift: 0,
        hoverScale: 1.025,
        shadow: false,
        borderRadius: BorderRadius.circular(12),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            key: section.keyName == null
                ? null
                : Key('staff-nav-${section.keyName}'),
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: selected ? SpPal.green : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  AnimatedRotation(
                    turns: selected ? 1 : 0,
                    duration: const Duration(milliseconds: 600),
                    curve: Curves.easeOutBack,
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: selected ? SpPal.card : SpPal.stone,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        section.icon,
                        size: 18,
                        color: selected ? SpPal.green : SpPal.ink,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      section.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: SpTypography.bodyMd.copyWith(
                        color: selected ? Colors.white : SpPal.ink,
                        fontWeight:
                            selected ? FontWeight.w800 : FontWeight.w600,
                      ),
                    ),
                  ),
                  if (section.badge > 0) _Count(count: section.badge),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Count extends StatelessWidget {
  const _Count({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 20),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: SpPal.red,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: SpPal.card, width: 1.5),
      ),
      child: Text(
        '$count',
        textAlign: TextAlign.center,
        style: SpTypography.labelSm.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w800,
          height: 1.3,
        ),
      ),
    );
  }
}

/// Phones: the green header with who is signed in, language and sign out.
class _PhoneHeader extends StatelessWidget {
  const _PhoneHeader({required this.shell});

  final StaffShell shell;

  @override
  Widget build(BuildContext context) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    return Container(
      decoration: const BoxDecoration(
        color: _kHeader,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 10, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _WhoCard(
                shell: shell,
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SpLanguageButton(),
                    const SizedBox(width: 4),
                    Material(
                      color: Colors.white.withValues(alpha: 0.14),
                      shape: const CircleBorder(),
                      child: IconButton(
                        key: const Key('staff-password'),
                        tooltip: ar ? 'تغيير كلمة المرور' : 'Change password',
                        onPressed: () => showChangePassword(context),
                        icon: const Icon(Icons.lock_reset, color: Colors.white),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Material(
                      color: Colors.white.withValues(alpha: 0.14),
                      shape: const CircleBorder(),
                      child: IconButton(
                        key: const Key('staff-logout'),
                        tooltip: ar ? 'تسجيل الخروج' : 'Sign out',
                        onPressed: shell.onLogout,
                        icon: const Icon(Icons.logout, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
              if (shell.topActions.isNotEmpty) ...[
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final a in shell.topActions)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(end: 8),
                          child: _ActionPill(action: a, onDark: true),
                        ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Wide screens: a calm bar over every page. On the start side a greeting;
/// on the end side round shortcuts (a red count when
/// something waits, and then its name too) and the main action.
class _TopBar extends StatelessWidget {
  const _TopBar({required this.shell});

  final StaffShell shell;

  @override
  Widget build(BuildContext context) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final actions = shell.topActions;

    return Container(
      height: 72,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: const BoxDecoration(
        color: SpPal.paper,
        border: Border(bottom: BorderSide(color: kSpLine)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ar ? 'أهلاً، ${shell.userName}' : 'Hello, ${shell.userName}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SpTypography.titleMd.copyWith(
                    color: SpPal.ink,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
          for (final a in actions.where((a) => !a.primary))
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 8),
              child: _TopIcon(action: a),
            ),
          for (final a in actions.where((a) => a.primary))
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 14),
              child: _TopPrimary(action: a),
            ),
        ],
      ),
    );
  }
}

void _runTopAction(BuildContext context, StaffTopAction a) =>
    a.section != null ? StaffShell.goTo(context, a.section!) : a.onTap!();

/// A round shortcut; when something waits it grows to show its name and
/// the count, so it is seen without being loud the rest of the time.
class _TopIcon extends StatelessWidget {
  const _TopIcon({required this.action});

  final StaffTopAction action;

  @override
  Widget build(BuildContext context) {
    final a = action;
    final hot = a.badge > 0;
    return Tooltip(
      message: a.label,
      waitDuration: const Duration(milliseconds: 300),
      child: Material(
        color: hot ? const Color(0xFFFBF0DC) : SpPal.card,
        shape: StadiumBorder(
          side: BorderSide(
            color: hot ? SpPal.amber.withValues(alpha: 0.45) : kSpLine,
          ),
        ),
        child: InkWell(
          key: a.keyName == null ? null : Key('staff-top-${a.keyName}'),
          customBorder: const StadiumBorder(),
          onTap: () => _runTopAction(context, a),
          child: AnimatedSize(
            duration: const Duration(milliseconds: 180),
            child: SizedBox(
              height: 42,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: hot ? 12 : 10.5),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(a.icon, size: 20, color: SpPal.green),
                    if (hot) ...[
                      const SizedBox(width: 7),
                      Text(
                        a.label,
                        style: SpTypography.labelMd.copyWith(
                          color: SpPal.ink,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(width: 7),
                      Container(
                        constraints: const BoxConstraints(minWidth: 20),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 1),
                        decoration: BoxDecoration(
                          color: SpPal.red,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${a.badge}',
                          textAlign: TextAlign.center,
                          style: SpTypography.labelSm.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The bar's main action: a filled green button.
class _TopPrimary extends StatelessWidget {
  const _TopPrimary({required this.action});

  final StaffTopAction action;

  @override
  Widget build(BuildContext context) {
    final a = action;
    return Material(
      color: SpPal.green,
      shape: const StadiumBorder(),
      child: InkWell(
        key: a.keyName == null ? null : Key('staff-top-${a.keyName}'),
        customBorder: const StadiumBorder(),
        onTap: () => _runTopAction(context, a),
        child: SizedBox(
          height: 42,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(a.icon, size: 19, color: Colors.white),
                const SizedBox(width: 8),
                Text(
                  a.label,
                  style: SpTypography.labelMd.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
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

class _ActionPill extends StatelessWidget {
  const _ActionPill({required this.action, this.onDark = false});

  final StaffTopAction action;

  /// On the green phone header.
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final a = action;
    final fg = onDark ? Colors.white : SpPal.ink;
    return Material(
      color: onDark ? Colors.white.withValues(alpha: 0.14) : SpPal.card,
      shape: StadiumBorder(
        side: BorderSide(color: onDark ? Colors.white24 : kSpLine),
      ),
      child: InkWell(
        key: a.keyName == null ? null : Key('staff-top-${a.keyName}'),
        customBorder: const StadiumBorder(),
        onTap: () => _runTopAction(context, a),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 9, 14, 9),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(a.icon,
                  size: 19, color: onDark ? Colors.white : SpPal.green),
              const SizedBox(width: 7),
              Text(
                a.label,
                style: SpTypography.labelMd.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (a.badge > 0) ...[
                const SizedBox(width: 7),
                Container(
                  constraints: const BoxConstraints(minWidth: 20),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                  decoration: BoxDecoration(
                    color: SpPal.red,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${a.badge}',
                    textAlign: TextAlign.center,
                    style: SpTypography.labelSm.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Phones: the same floating bar as the customer app.
class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.sections,
    required this.current,
    required this.onSelect,
  });

  final List<StaffSection> sections;
  final int current;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        height: 70,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
        decoration: BoxDecoration(
          color: SpPal.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: kSpLine),
          boxShadow: const [
            BoxShadow(
              color: Color(0x14000000),
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            for (final (i, s) in sections.indexed)
              Expanded(
                child: _BarItem(
                  section: s,
                  selected: i == current,
                  onTap: () => onSelect(i),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _BarItem extends StatelessWidget {
  const _BarItem({
    required this.section,
    required this.selected,
    required this.onTap,
  });

  final StaffSection section;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: section.label,
      child: InkWell(
        key: section.keyName == null
            ? null
            : Key('staff-nav-${section.keyName}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 46,
                  height: 30,
                  decoration: BoxDecoration(
                    color: selected ? SpPal.stone : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: selected ? SpPal.ink : Colors.transparent,
                      width: 1.2,
                    ),
                  ),
                  child: Icon(
                    section.icon,
                    size: 21,
                    color: selected ? SpPal.red : SpPal.muted,
                  ),
                ),
                if (section.badge > 0)
                  PositionedDirectional(
                    top: -6,
                    end: -6,
                    child: _Count(count: section.badge),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              section.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: SpTypography.labelSm.copyWith(
                color: selected ? SpPal.ink : SpPal.muted,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Phones with many sections (admin): a row of pills under the header.
class _SectionPills extends StatelessWidget {
  const _SectionPills({
    required this.sections,
    required this.current,
    required this.onSelect,
  });

  final List<StaffSection> sections;
  final int current;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
        children: [
          for (final (i, s) in sections.indexed)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 6),
              child: InkWell(
                key: s.keyName == null ? null : Key('staff-nav-${s.keyName}'),
                onTap: () => onSelect(i),
                borderRadius: BorderRadius.circular(20),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: i == current ? SpPal.green : SpPal.card,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: i == current ? SpPal.green : kSpLine,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        s.icon,
                        size: 16,
                        color: i == current ? Colors.white : SpPal.green,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        s.label,
                        style: SpTypography.labelMd.copyWith(
                          color: i == current ? Colors.white : SpPal.ink,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (s.badge > 0) ...[
                        const SizedBox(width: 6),
                        _Count(count: s.badge),
                      ],
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Number tile used on the staff overview pages: a coloured stitch on the
/// side, the icon in a soft square, the number big.
class StaffStat extends StatelessWidget {
  const StaffStat({
    super.key,
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
    this.onTap,
  });

  final IconData icon;
  final Color color;
  final String value;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: SpPal.card,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: kSpLine),
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(width: 5, color: color),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(icon, color: color, size: 21),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                value,
                                style: SpTypography.titleMd.copyWith(
                                  color: SpPal.ink,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              Text(
                                label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: SpTypography.labelSm
                                    .copyWith(color: SpPal.muted),
                              ),
                            ],
                          ),
                        ),
                      ],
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

/// Stat tiles in a grid: 2 per row on phones (an odd last one fills its
/// row), up to 4 on wide screens.
class StaffStatGrid extends StatelessWidget {
  const StaffStatGrid({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final perRow = c.maxWidth >= 700 ? children.length.clamp(1, 4) : 2;
        final w = (c.maxWidth - (perRow - 1) * 10) / perRow;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (var i = 0; i < children.length; i++)
              SizedBox(
                // An odd tile left alone on the last row takes the full row.
                width: perRow == 2 &&
                        children.length.isOdd &&
                        i == children.length - 1
                    ? c.maxWidth
                    : w,
                child: children[i],
              ),
          ],
        );
      },
    );
  }
}

/// A titled card group on staff pages.
class StaffPanel extends StatelessWidget {
  const StaffPanel({
    super.key,
    required this.title,
    required this.child,
    this.icon,
    this.trailing,
  });

  final String title;
  final IconData? icon;
  final Widget? trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: spInkCard(radius: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Container(
                  width: 30,
                  height: 30,
                  decoration: const BoxDecoration(
                    color: SpPal.green,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 16, color: Colors.white),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Text(
                  title,
                  style: SpTypography.labelLg.copyWith(
                    color: SpPal.ink,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
          const SizedBox(height: 10),
          const SpTatreezBand.subtle(),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

/// On / off as two big halves ("On shift" / "Off") instead of a small
/// switch, so it is clear which one is on.
class StaffToggle extends StatelessWidget {
  const StaffToggle({
    super.key,
    required this.value,
    required this.onChanged,
    required this.onLabel,
    required this.offLabel,
    this.onIcon = Icons.check_circle,
    this.offIcon = Icons.pause_circle_outline,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final String onLabel;
  final String offLabel;
  final IconData onIcon;
  final IconData offIcon;

  @override
  Widget build(BuildContext context) {
    Widget half(bool forOn) {
      final selected = value == forOn;
      final color = forOn ? SpPal.green : SpPal.ink;
      return Expanded(
        child: InkWell(
          key: Key('staff-toggle-${forOn ? 'on' : 'off'}'),
          onTap: selected ? null : () => onChanged(forOn),
          borderRadius: BorderRadius.circular(10),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(vertical: 11),
            decoration: BoxDecoration(
              color: selected ? color : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  forOn ? onIcon : offIcon,
                  size: 18,
                  color: selected ? Colors.white : SpPal.muted,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    forOn ? onLabel : offLabel,
                    overflow: TextOverflow.ellipsis,
                    style: SpTypography.labelLg.copyWith(
                      color: selected ? Colors.white : SpPal.muted,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: SpPal.stone,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: kSpLine),
      ),
      child: Row(children: [half(true), half(false)]),
    );
  }
}
