import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_typography.dart';
import 'sp_tatreez.dart';
import 'sp_image.dart';

//// Each family of pages gets its own header so the app doesn't look like one
/// screen repeated: shopping pages a red embroidered banner, garden pages a
/// green field with a cypress emblem, engineer pages an indigo badge, and
/// account pages the plain paper heading.
enum SpPageTone { plain, shop, garden, expert }

SpPageTone _toneFor(SpTatreezPattern pattern) => switch (pattern) {
      SpTatreezPattern.diamond => SpPageTone.shop,
      SpTatreezPattern.cypress => SpPageTone.garden,
      _ => SpPageTone.plain,
    };

const Color _kGardenPaper = Color(0xFFF0F0E1);
const Color _kShopRed = Color(0xFF8C1D25);
const Color _kOnRed = Color(0xFFFBEFE3);

/// Full-screen page pushed over the shell (cart, orders, settings...):
/// a header in the page family's style, scrolling body and an optional
/// pinned bottom bar.
class SpSubPage extends StatelessWidget {
  const SpSubPage({
    super.key,
    required this.title,
    required this.children,
    this.eyebrow,
    this.subtitle,
    this.trailing,
    this.bottomBar,
    this.pattern = SpTatreezPattern.star,
    this.tone,
    this.icon,
    this.maxWidth = 760,
    this.header,
  });

  /// Replaces the usual heading (a [SpHeroHeader], say). It brings its own
  /// back button under the app's top bar.
  final Widget? header;

  final String title;
  final String? eyebrow;
  final String? subtitle;
  final Widget? trailing;
  final List<Widget> children;
  final Widget? bottomBar;
  final SpTatreezPattern pattern;

  /// Header style; by default it follows [pattern].
  final SpPageTone? tone;

  /// Badge icon for the engineer header.
  final IconData? icon;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    // Opened as a quick panel over the current screen: the panel already
    // has the title, so show just the page's content.
    if (SpPanelScope.of(context)) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (subtitle != null || trailing != null) ...[
            Row(
              children: [
                Expanded(
                  child: subtitle == null
                      ? const SizedBox.shrink()
                      : Text(
                          subtitle!,
                          style:
                              SpTypography.bodyMd.copyWith(color: SpPal.muted),
                        ),
                ),
                if (trailing != null) trailing!,
              ],
            ),
            const SizedBox(height: 14),
          ],
          ...children,
          if (bottomBar != null) ...[
            const SizedBox(height: 14),
            bottomBar!,
          ],
        ],
      );
    }

    final t = tone ?? _toneFor(pattern);
    final bg = t == SpPageTone.garden ? _kGardenPaper : SpPal.paper;
    // Under the app's top bar (customer pages): no second bar of its own;
    // the back arrow sits beside the title instead.
    final underBar = SpShellBarScope.of(context) && t != SpPageTone.shop;
    final heading = header ??
        switch (t) {
          SpPageTone.shop => const SizedBox(height: 4),
          SpPageTone.garden => _GardenHeading(title: title, subtitle: subtitle),
          SpPageTone.expert => _ExpertHeading(
              title: title,
              subtitle: subtitle,
              icon: icon ?? Icons.engineering_outlined,
            ),
          SpPageTone.plain => _PlainHeading(title: title, subtitle: subtitle),
        };

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: Column(
          children: [
            if (t == SpPageTone.shop)
              _ShopBanner(
                title: title,
                subtitle: subtitle,
                trailing: trailing,
                pattern: pattern,
                maxWidth: maxWidth,
              )
            else if (!underBar) ...[
              SpTatreezBand.subtle(
                pattern: pattern,
                tint: switch (t) {
                  SpPageTone.garden => SpPal.green,
                  SpPageTone.expert => SpPal.indigo,
                  _ => null,
                },
              ),
              _TopBar(trailing: trailing, color: SpPal.ink),
            ],
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(20, underBar ? 12 : 0, 20, 32),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: maxWidth),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (underBar && header == null)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: IconButton(
                                  key: const Key('sub-page-back'),
                                  tooltip: MaterialLocalizations.of(context)
                                      .backButtonTooltip,
                                  onPressed: () => spPopOrHome(context),
                                  icon: const Icon(Icons.arrow_back),
                                  color: SpPal.ink,
                                  visualDensity: VisualDensity.compact,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Expanded(child: heading),
                              if (trailing != null) trailing!,
                            ],
                          )
                        else
                          heading,
                        const SizedBox(height: 20),
                        ...children,
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (bottomBar != null)
              DecoratedBox(
                decoration: const BoxDecoration(
                  color: SpPal.card,
                  border: Border(
                    top: BorderSide(color: Color(0x4D201B16)),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: maxWidth),
                      child: bottomBar,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.trailing, required this.color});

  final Widget? trailing;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 12, 0),
      child: Row(
        children: [
          IconButton(
            key: const Key('sub-page-back'),
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            onPressed: () => spPopOrHome(context),
            // arrow_back mirrors automatically in RTL.
            icon: const Icon(Icons.arrow_back),
            color: color,
          ),
          const Spacer(),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

/// Account / settings pages: title with a short red stitch under it.
class _PlainHeading extends StatelessWidget {
  const _PlainHeading({required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SpPageHeading(title: title, subtitle: subtitle),
        const SizedBox(height: 10),
        Container(
          width: 36,
          height: 3,
          decoration: BoxDecoration(
            color: SpPal.red,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ],
    );
  }
}

/// Shopping pages: a deep red banner with a pale embroidered strip.
class _ShopBanner extends StatelessWidget {
  const _ShopBanner({
    required this.title,
    required this.subtitle,
    required this.trailing,
    required this.pattern,
    required this.maxWidth,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final SpTatreezPattern pattern;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      decoration: const BoxDecoration(
        color: _kShopRed,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(22)),
      ),
      child: Column(
        children: [
          IconTheme(
            data: const IconThemeData(color: _kOnRed),
            child: DefaultTextStyle.merge(
              style: const TextStyle(color: _kOnRed),
              child: _TopBar(trailing: trailing, color: _kOnRed),
            ),
          ),
          Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      title,
                      style: SpTypography.headlineLgMobile
                          .copyWith(color: _kOnRed),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        subtitle!,
                        style: SpTypography.bodyMd.copyWith(
                          color: _kOnRed.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Opacity(
              opacity: 0.45,
              child: SpTatreezBand(cell: 1.6, pattern: pattern, tint: _kOnRed),
            ),
          ),
        ],
      ),
    );
  }
}

/// Garden pages: green title beside a large cypress emblem.
class _GardenHeading extends StatelessWidget {
  const _GardenHeading({required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      decoration: BoxDecoration(
        color: SpPal.green.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: SpPal.green.withValues(alpha: 0.18)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: SpTypography.headlineLgMobile
                      .copyWith(color: const Color(0xFF1F4A2B)),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    subtitle!,
                    style: SpTypography.bodyMd.copyWith(color: SpPal.muted),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          SpTatreezMotif(
            pattern: SpTatreezPattern.cypress,
            cell: 6,
            color: SpPal.green.withValues(alpha: 0.55),
          ),
        ],
      ),
    );
  }
}

/// Engineer pages: indigo badge, title, and an indigo edge.
class _ExpertHeading extends StatelessWidget {
  const _ExpertHeading({
    required this.title,
    required this.icon,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.only(start: 14),
      decoration: const BoxDecoration(
        border: BorderDirectional(
          start: BorderSide(color: SpPal.indigo, width: 4),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              color: SpPal.indigo,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: SpTypography.headlineLgMobile
                      .copyWith(color: SpPal.indigo),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: SpTypography.bodyMd.copyWith(color: SpPal.muted),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Wraps text that must read left-to-right (phone numbers, order ids) so it
/// isn't reversed inside Arabic sentences.
/// An isolate (not the older embedding marks), which Flutter's text layout
/// honours, so '07:00 – 09:00' stays in that order.
String ltr(String text) => '\u2066$text\u2069';

/// The gap a bottom sheet must leave under its content so its last row stays
/// on screen: the keyboard when it is open, otherwise the phone's navigation
/// bar. [showModalBottomSheet] only keeps clear of the top system bar, so a
/// sheet drawn down to the edge would otherwise hide its footer, input or
/// buttons behind the navigation bar.
double spSheetBottomInset(BuildContext context) {
  final mq = MediaQuery.of(context);
  return math.max(mq.viewInsets.bottom, mq.padding.bottom);
}

/// Marks a page shown inside a quick panel (see `showPageAsPanel`), so
/// [SpSubPage] draws only its content and "back" closes the panel.
/// Set by the customer page frame, which already shows the app's top bar.
class SpShellBarScope extends InheritedWidget {
  const SpShellBarScope({super.key, required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SpShellBarScope>() != null;

  @override
  bool updateShouldNotify(SpShellBarScope oldWidget) => false;
}

class SpPanelScope extends InheritedWidget {
  const SpPanelScope({super.key, required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SpPanelScope>() != null;

  @override
  bool updateShouldNotify(SpPanelScope oldWidget) => false;
}

/// Goes back, or to home when the page was opened directly (deep link / web).
/// Inside a quick panel it closes the panel.
void spPopOrHome(BuildContext context) {
  if (SpPanelScope.of(context)) {
    Navigator.of(context).pop();
  } else if (context.canPop()) {
    context.pop();
  } else {
    context.go('/home');
  }
}

/// Before going to another page from inside a quick panel: closes the
/// panel and returns a context that is still on screen to navigate from.
/// Outside a panel it returns [context] as is.
BuildContext spLeavePanel(BuildContext context) {
  if (!SpPanelScope.of(context)) return context;
  final nav = Navigator.of(context);
  final host = nav.overlay!.context;
  nav.pop();
  return host;
}

/// Floating ink snack bar used across the app.
void spSnack(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: SpPal.ink,
        content: Text(
          text,
          style: SpTypography.bodyMd.copyWith(color: Colors.white),
        ),
      ),
    );
}

/// Centred empty state inside an embroidered panel.
class SpEmptyState extends StatelessWidget {
  const SpEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    this.action,
  });

  final IconData icon;
  final String title;
  final String body;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return SpEmbroideredPanel(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          SpIconBadge(icon: icon, size: 64),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: SpTypography.titleMd.copyWith(
              color: SpPal.ink,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            body,
            textAlign: TextAlign.center,
            style: SpTypography.bodyMd.copyWith(color: SpPal.muted),
          ),
          if (action != null) ...[const SizedBox(height: 18), action!],
        ],
      ),
    );
  }
}

/// Square photo with an ink outline.
class SpPhoto extends StatelessWidget {
  const SpPhoto({
    super.key,
    required this.asset,
    this.size = 64,
    this.radius = 8,
  });

  final String? asset;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: spInkCard(color: SpPal.stone, radius: radius, width: 1.2),
      clipBehavior: Clip.antiAlias,
      child: asset == null
          ? Icon(Icons.eco, color: SpPal.green, size: size * 0.45)
          : spImage(
              asset!,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) =>
                  Icon(Icons.eco, color: SpPal.green, size: size * 0.45),
            ),
    );
  }
}

/// − qty + stepper with ink outline.
class SpQuantityStepper extends StatelessWidget {
  const SpQuantityStepper({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
  });

  final int value;
  final int min;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget button(IconData icon, VoidCallback? onTap) => InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(6),
          child: SizedBox(
            width: 32,
            height: 32,
            child: Icon(
              icon,
              size: 18,
              color: onTap == null ? SpPal.muted : SpPal.ink,
            ),
          ),
        );

    return Container(
      decoration: spInkCard(color: SpPal.paper, radius: 8, width: 1.2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          button(Icons.remove, value > min ? () => onChanged(value - 1) : null),
          SizedBox(
            width: 28,
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: SpTypography.labelLg.copyWith(
                color: SpPal.ink,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          button(Icons.add, () => onChanged(value + 1)),
        ],
      ),
    );
  }
}

/// Label / value row used in order summaries.
class SpSummaryRow extends StatelessWidget {
  const SpSummaryRow({
    super.key,
    required this.label,
    required this.value,
    this.bold = false,
    this.valueColor = SpPal.ink,
  });

  final String label;
  final String value;
  final bool bold;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    final style = (bold ? SpTypography.titleMd : SpTypography.bodyMd).copyWith(
      color: SpPal.ink,
      fontWeight: bold ? FontWeight.w900 : FontWeight.w500,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(value, style: style.copyWith(color: valueColor)),
        ],
      ),
    );
  }
}

/// Ink text field with a label above it.
class SpInkField extends StatelessWidget {
  const SpInkField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.icon,
    this.keyboardType,
    this.autofocus = false,
    this.maxLines = 1,
    this.obscure = false,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;
  final IconData? icon;
  final TextInputType? keyboardType;
  final bool autofocus;
  final int maxLines;

  /// Hides the text (passwords).
  final bool obscure;

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder outline(Color color, double width) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: color, width: width),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: SpTypography.labelMd.copyWith(
            color: SpPal.ink,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          autofocus: autofocus,
          keyboardType: keyboardType,
          maxLines: obscure ? 1 : maxLines,
          obscureText: obscure,
          style: SpTypography.bodyMd.copyWith(color: SpPal.ink),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: SpTypography.bodyMd.copyWith(color: SpPal.muted),
            prefixIcon:
                icon == null ? null : Icon(icon, size: 20, color: SpPal.green),
            filled: true,
            fillColor: SpPal.paper,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 14,
            ),
            enabledBorder: outline(SpPal.ink, 1.2),
            focusedBorder: outline(SpPal.green, 2),
            border: outline(SpPal.ink, 1.2),
          ),
        ),
      ],
    );
  }
}
