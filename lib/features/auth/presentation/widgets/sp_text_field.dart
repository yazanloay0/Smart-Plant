import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';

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

  final bool obscure;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 2, bottom: 7),
          child: Text(
            label,
            style: SpTypography.labelMd.copyWith(
              color: SpColors.onSurface,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
            ),
          ),
        ),
        Focus(
          child: Builder(
            builder: (context) {
              final bool focused = Focus.of(context).hasFocus;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                curve: Curves.easeOut,
                decoration: BoxDecoration(
                  color: SpColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: focused ? SpColors.primary : SpColors.hairline,
                  ),
                  boxShadow: focused
                      ? [
                          BoxShadow(
                            color: SpColors.primary.withValues(alpha: 0.14),
                            spreadRadius: 3,
                          ),
                        ]
                      : const [
                          BoxShadow(
                            color: SpColors.headerShadow,
                            blurRadius: 6,
                            offset: Offset(0, 1),
                          ),
                        ],
                ),
                padding: const EdgeInsetsDirectional.fromSTEB(10, 0, 10, 0),
                child: Row(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      curve: Curves.easeOut,
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: focused
                            ? SpColors.primary.withValues(alpha: 0.10)
                            : SpColors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        icon,
                        size: 18,
                        color: focused ? SpColors.primary : SpColors.outline,
                      ),
                    ),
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
                          letterSpacing: obscure ? 2.4 : 0,
                        ),
                        decoration: InputDecoration(
                          isDense: true,
                          filled: false,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          hintText: hint,
                          hintStyle: SpTypography.bodyMd
                              .copyWith(color: SpColors.outline),
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 14),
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
