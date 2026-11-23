import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/app_typography.dart';
import 'sp_tatreez.dart';
import 'sp_image.dart';

/// Full-screen page pushed over the shell (cart, orders, settings...):
/// tatreez band, back button, page heading, scrolling body and an optional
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
    this.maxWidth = 760,
  });

  final String title;
  final String? eyebrow;
  final String? subtitle;
  final Widget? trailing;
  final List<Widget> children;
  final Widget? bottomBar;
  final SpTatreezPattern pattern;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SpPal.paper,
      body: SafeArea(
        child: Column(
          children: [
            SpTatreezBand.subtle(pattern: pattern),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 12, 0),
              child: Row(
                children: [
                  IconButton(
                    key: const Key('sub-page-back'),
                    tooltip:
                        MaterialLocalizations.of(context).backButtonTooltip,
                    onPressed: () => spPopOrHome(context),
                    // arrow_back mirrors automatically in RTL.
                    icon: const Icon(Icons.arrow_back),
                    color: SpPal.ink,
                  ),
                  const Spacer(),
                  if (trailing != null) trailing!,
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: maxWidth),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SpPageHeading(
                          // Pages read cleaner with just the title.
                          eyebrow: null,
                          title: title,
                          subtitle: subtitle,
                          pattern: pattern,
                        ),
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

/// Wraps text that must read left-to-right (phone numbers, order ids) so it
/// isn't reversed inside Arabic sentences.
String ltr(String text) => '\u202A$text\u202C';

/// Goes back, or to home when the page was opened directly (deep link / web).
void spPopOrHome(BuildContext context) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go('/home');
  }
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
  });

  final TextEditingController controller;
  final String label;
  final String? hint;
  final IconData? icon;
  final TextInputType? keyboardType;
  final bool autofocus;
  final int maxLines;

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
          maxLines: maxLines,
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
