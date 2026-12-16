import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/sp_language_button.dart';
import '../../../../core/widgets/sp_motion.dart';
import '../../../../core/widgets/sp_tatreez.dart';
import 'auth_brand_panel.dart';

/// Shared pieces of the sign-in and sign-up pages, so both look the same:
/// the page layout, the header, the fields, the main button and the links.

/// Soft border colour of the fields at rest.
const Color _kFieldLine = Color(0xFFDCD3C1);

/// The page: on wide screens the photo sits in a rounded frame on one side
/// and the form floats clean on the other; on phones the photo is a strip
/// with rounded bottom corners and the form is a sheet rising over it.
class AuthPage extends StatelessWidget {
  const AuthPage({
    super.key,
    required this.panel,
    required this.compactPanel,
    required this.children,
  });

  /// The big photo panel (wide screens).
  final AuthBrandPanel panel;

  /// The short photo strip (phones).
  final AuthBrandPanel compactPanel;

  /// The form rows, top to bottom. Each one slides in after the last.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final form = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, child) in children.indexed)
          SpEntrance(
            index: i,
            step: const Duration(milliseconds: 45),
            maxDelay: const Duration(milliseconds: 450),
            child: child,
          ),
      ],
    );
    // While the phone keyboard is up the page may scroll, so the field
    // being typed in stays in view; otherwise everything fits on screen.
    final typing = MediaQuery.viewInsetsOf(context).bottom > 0;

    return Scaffold(
      backgroundColor: SpPal.paper,
      body: LayoutBuilder(builder: (context, c) {
        if (c.maxWidth >= 900) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: 5,
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 0, 16),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(28),
                    child: panel,
                  ),
                ),
              ),
              Expanded(
                flex: 5,
                child: SafeArea(
                  child: Column(
                    children: [
                      const _TopBar(onPhoto: false),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(40, 0, 40, 20),
                          child: _FitOnScreen(
                            scroll: typing,
                            maxWidth: 420,
                            child: form,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        }
        // Phone: a short photo strip with the logo, the form as a sheet
        // over its bottom edge, filling the rest of the screen.
        const strip = 150.0;
        const overlap = 26.0;
        return Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: strip,
              child: compactPanel,
            ),
            const Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(child: _TopBar(onPhoto: true)),
            ),
            Positioned.fill(
              top: strip - overlap,
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
                decoration: const BoxDecoration(
                  color: SpPal.paper,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                ),
                child: SafeArea(
                  top: false,
                  child: _FitOnScreen(scroll: typing, child: form),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}

/// Shows [child] whole in the space given: centred when it fits, shrunk a
/// little when the screen is short, never scrolling, unless [scroll] (the
/// keyboard is up), when it scrolls instead.
class _FitOnScreen extends StatelessWidget {
  const _FitOnScreen({
    required this.child,
    this.scroll = false,
    this.maxWidth = double.infinity,
  });

  final Widget child;
  final bool scroll;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final w = c.maxWidth < maxWidth ? c.maxWidth : maxWidth;
      final sized = SizedBox(width: w, child: child);
      // The tree stays the same whether or not the keyboard is up; only the
      // constraints change. Swapping in a different wrapper here would
      // recreate the fields, so tapping one would drop focus and replay the
      // entrance animations, which looks like the page reloading.
      return SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        physics: scroll
            ? const ClampingScrollPhysics()
            : const NeverScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: c.maxHeight,
            // While typing the form may grow and scroll; otherwise it is
            // capped to the screen so it shrinks to fit.
            maxHeight: scroll ? double.infinity : c.maxHeight,
          ),
          child: Align(
            alignment: Alignment.center,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: sized,
            ),
          ),
        ),
      );
    });
  }
}

/// Back on one side, language on the other. Over the photo on phones it
/// uses frosted white circles.
class _TopBar extends StatelessWidget {
  const _TopBar({required this.onPhoto});

  final bool onPhoto;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16, onPhoto ? 8 : 16, 16, 0),
      child: Row(
        children: [
          SpPress(
            borderRadius: const BorderRadius.all(Radius.circular(99)),
            child: Material(
              color:
                  onPhoto ? Colors.white.withValues(alpha: 0.9) : Colors.white,
              shape: const CircleBorder(
                side: BorderSide(color: _kFieldLine),
              ),
              child: IconButton(
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: () => context.canPop()
                    ? context.pop()
                    : context.go(AppRoutes.home),
                icon: const Icon(Icons.arrow_back_rounded),
                color: SpPal.ink,
              ),
            ),
          ),
          const Spacer(),
          const SpLanguageButton(large: true),
        ],
      ),
    );
  }
}

/// A leaf badge, the page title and a short line under it.
class AuthHeader extends StatelessWidget {
  const AuthHeader({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [SpPal.green, Color(0xFF3F8A55)],
              ),
              boxShadow: [
                BoxShadow(
                  color: SpPal.green.withValues(alpha: 0.3),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Icon(icon, color: Colors.white, size: 25),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: SpTypography.headlineMd.copyWith(
                    color: SpPal.ink,
                    fontWeight: FontWeight.w900,
                    fontSize: 26,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: SpTypography.bodyMd.copyWith(color: SpPal.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A labelled field: white, rounded, a soft border that turns green with a
/// glow while typing in it; its icon turns green too.
class AuthField extends StatefulWidget {
  const AuthField({
    super.key,
    required this.label,
    required this.icon,
    required this.hint,
    required this.controller,
    this.focusNode,
    this.obscure = false,
    this.keyboardType,
    this.textInputAction,
    this.onChanged,
    this.onSubmitted,
    this.trailing,
    this.autofillHints,
  });

  final String label;
  final IconData icon;
  final String hint;
  final TextEditingController controller;
  final FocusNode? focusNode;
  final bool obscure;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final Widget? trailing;
  final Iterable<String>? autofillHints;

  @override
  State<AuthField> createState() => _AuthFieldState();
}

class _AuthFieldState extends State<AuthField> {
  FocusNode? _own;
  FocusNode get _focus => widget.focusNode ?? (_own ??= FocusNode());
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocus);
  }

  void _onFocus() {
    if (_focus.hasFocus != _focused) setState(() => _focused = _focus.hasFocus);
  }

  @override
  void dispose() {
    _focus.removeListener(_onFocus);
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const r = BorderRadius.all(Radius.circular(14));
    const none = OutlineInputBorder(
      borderRadius: r,
      borderSide: BorderSide.none,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 200),
            style: SpTypography.labelMd.copyWith(
              color: _focused ? SpPal.green : SpPal.ink,
              fontWeight: FontWeight.w800,
            ),
            child: Text(widget.label),
          ),
          const SizedBox(height: 6),
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: r,
              border: Border.all(
                color: _focused ? SpPal.green : _kFieldLine,
                width: _focused ? 1.6 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: _focused
                      ? SpPal.green.withValues(alpha: 0.16)
                      : const Color(0x08000000),
                  blurRadius: _focused ? 0 : 6,
                  spreadRadius: _focused ? 4 : 0,
                  offset: _focused ? Offset.zero : const Offset(0, 2),
                ),
              ],
            ),
            child: TextField(
              controller: widget.controller,
              focusNode: _focus,
              obscureText: widget.obscure,
              keyboardType: widget.keyboardType,
              textInputAction: widget.textInputAction,
              onChanged: widget.onChanged,
              onSubmitted: widget.onSubmitted,
              autofillHints: widget.autofillHints,
              cursorColor: SpPal.green,
              style: SpTypography.bodyLg.copyWith(color: SpPal.ink),
              decoration: InputDecoration(
                hintText: widget.hint,
                hintStyle: SpTypography.bodyMd.copyWith(
                  color: SpPal.muted.withValues(alpha: 0.65),
                ),
                prefixIcon: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: Icon(
                    widget.icon,
                    key: ValueKey(_focused),
                    size: 20,
                    color: _focused ? SpPal.green : SpPal.muted,
                  ),
                ),
                suffixIcon: widget.trailing == null
                    ? null
                    : Padding(
                        padding: const EdgeInsetsDirectional.only(end: 10),
                        child: widget.trailing,
                      ),
                suffixIconConstraints:
                    const BoxConstraints(minWidth: 0, minHeight: 0),
                filled: false,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                border: none,
                enabledBorder: none,
                focusedBorder: none,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Green tick that pops in when the email looks right.
class AuthEmailTick extends StatelessWidget {
  const AuthEmailTick({super.key, required this.show});

  final bool show;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: show ? 1 : 0,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutBack,
      child: Container(
        width: 22,
        height: 22,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: SpPal.green,
        ),
        child: const Icon(Icons.check_rounded, size: 15, color: Colors.white),
      ),
    );
  }
}

/// The eye that shows or hides the password.
class AuthEyeButton extends StatelessWidget {
  const AuthEyeButton({super.key, required this.hidden, required this.onTap});

  final bool hidden;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onTap,
      visualDensity: VisualDensity.compact,
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
        child: Icon(
          hidden ? Icons.visibility_off_outlined : Icons.visibility_outlined,
          key: ValueKey(hidden),
          size: 20,
          color: SpPal.muted,
        ),
      ),
    );
  }
}

/// A small error line with an icon, sliding open when it appears.
class AuthError extends StatelessWidget {
  const AuthError({super.key, required this.text});

  final String? text;

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      child: text == null
          ? const SizedBox(width: double.infinity)
          : Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: SpPal.red.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: SpPal.red.withValues(alpha: 0.25)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.error_outline, size: 18, color: SpPal.red),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      text!,
                      style: SpTypography.labelMd.copyWith(color: SpPal.red),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

/// A rounded check box with its text; the whole line is tappable.
class AuthCheck extends StatelessWidget {
  const AuthCheck({
    super.key,
    required this.value,
    required this.onTap,
    required this.child,
  });

  final bool value;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: value ? SpPal.green : Colors.white,
              borderRadius: BorderRadius.circular(7),
              border: Border.all(
                color: value ? SpPal.green : _kFieldLine,
                width: 1.5,
              ),
            ),
            child: AnimatedScale(
              scale: value ? 1 : 0,
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutBack,
              child: const Icon(Icons.check_rounded,
                  size: 16, color: Colors.white),
            ),
          ),
          const SizedBox(width: 10),
          Flexible(child: child),
        ],
      ),
    );
  }
}

/// The main button: green, rounded, with a soft shadow; shows a spinner
/// while working and a tick when done.
class AuthPrimaryButton extends StatelessWidget {
  const AuthPrimaryButton({
    super.key,
    required this.label,
    required this.submittingLabel,
    required this.successLabel,
    required this.busy,
    required this.success,
    required this.onPressed,
  });

  final String label;
  final String submittingLabel;
  final String successLabel;
  final bool busy;
  final bool success;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    const r = BorderRadius.all(Radius.circular(14));
    final shown = success ? successLabel : (busy ? submittingLabel : label);
    return SpPress(
      borderRadius: r,
      shadow: false,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: r,
          gradient: const LinearGradient(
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
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: r,
            onTap: (busy || success) ? null : onPressed,
            child: SizedBox(
              height: 52,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: Row(
                  key: ValueKey(shown),
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (busy)
                      const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.4,
                          color: Colors.white,
                        ),
                      )
                    else if (success)
                      const Icon(Icons.check_circle,
                          size: 20, color: Colors.white),
                    if (busy || success) const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        shown,
                        overflow: TextOverflow.ellipsis,
                        style: SpTypography.labelLg.copyWith(
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    if (!busy && !success) ...[
                      const SizedBox(width: 8),
                      const Icon(Icons.arrow_forward_rounded,
                          size: 19, color: Colors.white),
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

/// "—— or ——".
class AuthOrDivider extends StatelessWidget {
  const AuthOrDivider({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          const Expanded(child: Divider(color: _kFieldLine)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              label,
              style: SpTypography.labelMd.copyWith(color: SpPal.muted),
            ),
          ),
          const Expanded(child: Divider(color: _kFieldLine)),
        ],
      ),
    );
  }
}

/// "No account yet? Create one" — the question and a green link.
class AuthSwitchLine extends StatelessWidget {
  const AuthSwitchLine({
    super.key,
    required this.question,
    required this.action,
    required this.onTap,
  });

  final String question;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 4,
        children: [
          Text(
            question,
            style: SpTypography.bodyMd.copyWith(color: SpPal.muted),
          ),
          TextButton(
            onPressed: onTap,
            style: TextButton.styleFrom(
              foregroundColor: SpPal.green,
              padding: const EdgeInsets.symmetric(horizontal: 6),
              minimumSize: const Size(0, 32),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              action,
              style: SpTypography.labelLg.copyWith(
                fontWeight: FontWeight.w900,
                color: SpPal.green,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Small outlined pills at the bottom (browse as a guest, join as a
/// company).
class AuthExtraLinks extends StatelessWidget {
  const AuthExtraLinks({super.key, required this.links});

  final List<AuthExtraLink> links;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final l in links)
            OutlinedButton.icon(
              key: l.key,
              onPressed: l.onTap,
              icon: Icon(l.icon, size: 17),
              label: Text(l.label),
              style: OutlinedButton.styleFrom(
                foregroundColor: l.strong ? SpPal.green : SpPal.muted,
                textStyle: SpTypography.labelMd.copyWith(
                  fontWeight: l.strong ? FontWeight.w800 : FontWeight.w600,
                ),
                side: BorderSide(
                  color: l.strong
                      ? SpPal.green.withValues(alpha: 0.4)
                      : _kFieldLine,
                ),
                shape: const StadiumBorder(),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                minimumSize: const Size(0, 38),
              ),
            ),
        ],
      ),
    );
  }
}

class AuthExtraLink {
  const AuthExtraLink({
    required this.icon,
    required this.label,
    required this.onTap,
    this.strong = false,
    this.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool strong;
  final Key? key;
}
