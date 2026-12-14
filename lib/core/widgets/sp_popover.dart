import 'package:flutter/material.dart';

import '../theme/app_typography.dart';
import 'sp_sub_page.dart';
import 'sp_tatreez.dart';

/// A quick panel over the current screen, for things that don't need a
/// page of their own (my orders, notifications...). On phones it slides up
/// from the bottom; on wide screens it drops down at the top corner, under
/// the header buttons. Close it by tapping outside, dragging it down or the
/// ✕ button.
Future<T?> showSpPopover<T>(
  BuildContext context, {
  required String title,
  required WidgetBuilder builder,
  IconData? icon,
  Widget? footer,
}) {
  final wide = MediaQuery.sizeOf(context).width >= 800;
  Widget panel(BuildContext ctx, {required bool sheet}) => _Panel(
        title: title,
        icon: icon,
        footer: footer,
        sheet: sheet,
        builder: builder,
      );

  if (!wide) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: SpPal.paper,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.85,
      ),
      // `useSafeArea` only keeps clear of the top system bar; lift the panel
      // above the phone's navigation bar too so the footer stays tappable.
      builder: (ctx) => SafeArea(
        top: false,
        child: panel(ctx, sheet: true),
      ),
    );
  }

  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: title,
    barrierColor: Colors.black.withValues(alpha: 0.18),
    transitionDuration: const Duration(milliseconds: 160),
    pageBuilder: (ctx, _, __) => SafeArea(
      child: Align(
        alignment: AlignmentDirectional.topEnd,
        child: Padding(
          padding: const EdgeInsetsDirectional.only(top: 64, end: 20),
          child: Material(
            color: SpPal.paper,
            elevation: 10,
            shadowColor: Colors.black26,
            borderRadius: BorderRadius.circular(16),
            clipBehavior: Clip.antiAlias,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: 420,
                maxHeight: MediaQuery.sizeOf(ctx).height * 0.8,
              ),
              child: panel(ctx, sheet: false),
            ),
          ),
        ),
      ),
    ),
    transitionBuilder: (ctx, anim, _, child) => FadeTransition(
      opacity: anim,
      child: SlideTransition(
        position: Tween(begin: const Offset(0, -0.03), end: Offset.zero)
            .animate(CurvedAnimation(parent: anim, curve: Curves.easeOut)),
        child: child,
      ),
    ),
  );
}

class _Panel extends StatelessWidget {
  const _Panel({
    required this.title,
    required this.builder,
    required this.sheet,
    this.icon,
    this.footer,
  });

  final String title;
  final IconData? icon;
  final WidgetBuilder builder;
  final Widget? footer;
  final bool sheet;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (sheet)
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 10),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: kSpLine,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(18, 12, 8, 6),
          child: Row(
            children: [
              if (icon != null) ...[
                Container(
                  width: 34,
                  height: 34,
                  decoration: const BoxDecoration(
                    color: SpPal.green,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 18, color: Colors.white),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Text(
                  title,
                  style: SpTypography.titleMd.copyWith(
                    color: SpPal.ink,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              IconButton(
                key: const Key('popover-close'),
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.close, color: SpPal.muted),
              ),
            ],
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 18),
          child: SpTatreezBand.subtle(),
        ),
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: builder(context),
          ),
        ),
        if (footer != null)
          Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: kSpLine)),
            ),
            child: footer,
          ),
      ],
    );
  }
}

/// Shows a whole page (one built with SpSubPage: offers, favourites,
/// addresses...) as a quick panel over the current screen instead of
/// opening it as a new page.
Future<void> showPageAsPanel(
  BuildContext context, {
  required String title,
  required Widget page,
  IconData? icon,
}) {
  return showSpPopover<void>(
    context,
    title: title,
    icon: icon,
    builder: (_) => SpPanelScope(child: page),
  );
}
