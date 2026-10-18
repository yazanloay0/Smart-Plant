import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';

/// Smart Planet text field — Flutter port of the sign-in card's input pattern:
///
/// - label above (`label-md`, on-surface)
/// - 12 px-radius container filled `surface-container-low`
/// - on focus: fill brightens to `surface-container-lowest` + soft shadow
///   (CSS `focus-within:bg-surface-container-lowest focus-within:shadow-sm`)
/// - 20 px leading Material icon in `outline` grey
/// - optional trailing widget (password eye toggle / email check badge)
///
/// Both sign-in inputs (email + password) render through this single widget,
/// which is what keeps the card visually consistent.
class SpTextField extends StatelessWidget {
  const SpTextField({
    super.key,
    required this.label,
    required this.icon,
    this.controller,
    this.focusNode,
    this.hint,
    this.obscure = false,
    this.keyboardType,
    this.textInputAction,
    this.onChanged,
    this.onSubmitted,
    this.trailing,
  });

  final String label;
  final IconData icon;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? hint;

  /// `type="password"` — letter-spacing widens so dots read like the mock.
  final bool obscure;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  /// Rendered at the right edge (visibility toggle, validation badge...).
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: SpTypography.labelMd.copyWith(color: SpColors.onSurface),
        ),
        const SizedBox(height: 6),
        Focus(
          child: Builder(
            builder: (context) {
              final bool focused = Focus.of(context).hasFocus;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                decoration: BoxDecoration(
                  color: focused
                      ? SpColors.surfaceContainerLowest
                      : SpColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: focused
                      ? [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            offset: const Offset(0, 1),
                            blurRadius: 4,
                          ),
                        ]
                      : null,
                ),
                padding: const EdgeInsets.fromLTRB(16, 0, 10, 0),
                child: Row(
                  children: [
                    Icon(icon, size: 20, color: SpColors.outline),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: controller,
                        focusNode: focusNode,
                        obscureText: obscure,
                        keyboardType: keyboardType,
                        textInputAction: textInputAction,
                        onChanged: onChanged,
                        onSubmitted: onSubmitted,
                        cursorColor: SpColors.primary,
                        style: SpTypography.bodyMd.copyWith(
                          color: SpColors.onSurface,
                          // `tracking-wider` from the design's password input.
                          letterSpacing: obscure ? 2.4 : 0,
                        ),
                        decoration: InputDecoration(
                          isDense: true,
                          border: InputBorder.none,
                          hintText: hint,
                          hintStyle: SpTypography.bodyMd
                              .copyWith(color: SpColors.outline),
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 15),
                        ),
                      ),
                    ),
                    if (trailing != null) trailing!,
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
