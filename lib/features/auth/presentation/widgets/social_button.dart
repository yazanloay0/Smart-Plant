import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';

/// Brand SVGs copied verbatim from the Stitch sign-in screen, so the logos
/// stay pixel-identical to the design (no generic stand-in icons).
///
/// Apple's path is monochrome - `fill="#0B1F14"` (on-surface) replaces the
/// prototype's `fill-current`. Google's four paths keep their brand colors.
const String _kAppleLogoSvg = '''
<svg viewBox="0 0 24 24" xmlns="http://www.w3.org/2000/svg">
  <path fill="#0B1F14" d="M18.71 19.5c-.83 1.24-1.71 2.45-3.05 2.47-1.34.03-1.77-.79-3.29-.79-1.53 0-2 .77-3.27.82-1.31.05-2.3-1.32-3.14-2.53C4.25 17 2.94 12.45 4.7 9.39c.87-1.52 2.43-2.48 4.12-2.51 1.28-.02 2.5.87 3.29.87.78 0 2.26-1.07 3.81-.91.65.03 2.47.26 3.64 1.98-.09.06-2.17 1.28-2.15 3.81.03 3.02 2.65 4.03 2.68 4.04-.03.07-.42 1.44-1.38 2.83M15.97 6.37c.61-.75 1.04-1.8.92-2.87-.9.04-2.02.61-2.67 1.37-.58.67-1.09 1.74-.96 2.78 1.01.08 2.06-.52 2.71-1.28z"/>
</svg>''';

const String _kGoogleLogoSvg = '''
<svg viewBox="0 0 24 24" xmlns="http://www.w3.org/2000/svg">
  <path fill="#4285F4" d="M23.745 12.27c0-.7-.06-1.4-.19-2.07H12v4.51h6.6c-.29 1.52-1.14 2.82-2.4 3.68v3.05h3.88c2.27-2.09 3.66-5.17 3.66-9.17z"/>
  <path fill="#34A853" d="M12 24c3.24 0 5.95-1.08 7.93-2.91l-3.88-3.05c-1.08.72-2.45 1.16-4.05 1.16-3.12 0-5.77-2.1-6.72-4.93H1.25v3.15C3.26 21.36 7.33 24 12 24z"/>
  <path fill="#FBBC05" d="M5.28 14.27c-.25-.72-.38-1.49-.38-2.27s.13-1.55.38-2.27V6.58H1.25C.45 8.18 0 9.99 0 12s.45 3.82 1.25 5.42l4.03-3.15z"/>
  <path fill="#EA4335" d="M12 4.75c1.77 0 3.35.61 4.6 1.8l3.42-3.42C17.95 1.19 15.24 0 12 0 7.33 0 3.26 2.64 1.25 6.58l4.03 3.15c.95-2.83 3.6-4.98 6.72-4.98z"/>
</svg>''';

/// Public handles so callers/tests can reference the same artwork.
const String kAppleLogoSvg = _kAppleLogoSvg;
const String kGoogleLogoSvg = _kGoogleLogoSvg;

/// Full-width third-party identity provider button - port of the prototype's
/// `grid-cols-1` social block: `surface-container-low` fill, 12 px radius,
/// 20 px brand SVG + `label-lg` text, press-scale of 0.99.
///
/// Rendering is hardened: the logo is excluded from semantics (the label
/// text already conveys meaning) and an `errorBuilder` keeps a malformed
/// SVG string from crashing the whole screen.
class SocialButton extends StatelessWidget {
  const SocialButton({
    super.key,
    required this.label,
    required this.svgData,
    this.monochromeTint,
    this.onTap,
  });

  final String label;
  final String svgData;

  /// Optional flat re-tint for MONOCHROME logos (Apple). Leave null for
  /// full-color brand art (Google) - a srcIn filter would flatten every
  /// path to one color. Applied at render time so the tint always follows
  /// the active theme instead of the SVG's hardcoded light-theme fill.
  final Color? monochromeTint;

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      pressedScale: 0.99,
      child: Material(
        color: SpColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SvgPicture.string(
                  svgData,
                  width: 20,
                  height: 20,
                  excludeFromSemantics: true,
                  colorFilter: monochromeTint == null
                      ? null
                      : ColorFilter.mode(monochromeTint!, BlendMode.srcIn),
                  errorBuilder: (_, __, ___) =>
                      const SizedBox(width: 20, height: 20),
                ),
                const SizedBox(width: 10),
                Text(
                  label,
                  style:
                      SpTypography.labelLg.copyWith(color: SpColors.onSurface),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Shared press-feedback helper: wraps its child in a scale animation while
/// held down (CSS `active:scale-[0.98]` / `[0.99]` in the prototypes).
///
/// Deliberately PUBLIC (no leading underscore): a private name is only
/// visible inside its own library/file, and the sign-in screen's primary
/// CTA reuses this from `sign_in_screen.dart`. Cross-file widgets must not
/// start with `_`.
class PressScale extends StatefulWidget {
  const PressScale({super.key, required this.child, this.pressedScale = 0.98});

  final Widget child;
  final double pressedScale;

  @override
  State<PressScale> createState() => PressScaleState();
}

class PressScaleState extends State<PressScale> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? widget.pressedScale : 1.0,
        duration: const Duration(milliseconds: 120),
        child: widget.child,
      ),
    );
  }
}
