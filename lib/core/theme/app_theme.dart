import 'package:flutter/material.dart';

import '../widgets/sp_motion.dart';
import 'app_colors.dart';
import 'app_typography.dart';

ThemeData buildSpTheme() {
  const scheme = ColorScheme.light(
    primary: SpColors.primary,
    onPrimary: SpColors.onPrimary,
    primaryContainer: SpColors.primaryContainer,
    secondary: SpColors.secondary,
    onSecondary: SpColors.onSecondary,
    secondaryContainer: SpColors.secondaryContainer,
    onSecondaryContainer: SpColors.onSecondaryContainer,
    surface: SpColors.surface,
    onSurface: SpColors.onSurface,
    onSurfaceVariant: SpColors.onSurfaceVariant,
    outline: SpColors.outline,
    outlineVariant: SpColors.outlineVariant,
    error: SpColors.danger,
    surfaceContainerHighest: SpColors.surfaceVariant,
  );

  const buttonShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(14)),
  );

  const cardShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(18)),
    side: BorderSide(color: SpColors.hairline),
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: SpColors.surface,
    fontFamily: 'Cairo',
    // A light ripple keeps taps smooth on low-end phones and the web;
    // InkSparkle recompiles a shader for every touch.
    splashFactory: InkRipple.splashFactory,
    // Pages fade in while rising a little (see SpPageTransitions).
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: SpPageTransitions(),
        TargetPlatform.iOS: SpPageTransitions(),
        TargetPlatform.windows: SpPageTransitions(),
        TargetPlatform.macOS: SpPageTransitions(),
        TargetPlatform.linux: SpPageTransitions(),
        TargetPlatform.fuchsia: SpPageTransitions(),
      },
    ),
    visualDensity: VisualDensity.standard,
    appBarTheme: AppBarTheme(
      backgroundColor: SpColors.surface,
      surfaceTintColor: Colors.transparent,
      foregroundColor: SpColors.onSurface,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: SpTypography.titleMd.copyWith(
        color: SpColors.onSurface,
        fontWeight: FontWeight.w700,
      ),
      iconTheme: const IconThemeData(color: SpColors.onSurface, size: 22),
    ),
    cardTheme: const CardThemeData(
      color: SpColors.surfaceContainerLowest,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: cardShape,
      clipBehavior: Clip.antiAlias,
    ),
    dividerTheme: const DividerThemeData(
      color: SpColors.hairline,
      thickness: 1,
      space: 1,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: buttonShape,
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        minimumSize: const Size(0, 48),
        textStyle: SpTypography.labelLg.copyWith(fontWeight: FontWeight.w700),
      ).copyWith(
        foregroundBuilder: spButtonForeground,
        elevation: _hoverLift,
        shadowColor: const WidgetStatePropertyAll(Color(0x55000000)),
        animationDuration: const Duration(milliseconds: 220),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        shape: buttonShape,
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        minimumSize: const Size(0, 48),
        backgroundColor: SpColors.primary,
        foregroundColor: SpColors.onPrimary,
        elevation: 0,
        textStyle: SpTypography.labelLg.copyWith(fontWeight: FontWeight.w700),
      ).copyWith(
        foregroundBuilder: spButtonForeground,
        elevation: _hoverLift,
        shadowColor: const WidgetStatePropertyAll(Color(0x55000000)),
        animationDuration: const Duration(milliseconds: 220),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: buttonShape,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
        minimumSize: const Size(0, 48),
        foregroundColor: SpColors.primary,
        side: const BorderSide(color: SpColors.outlineVariant),
        textStyle: SpTypography.labelLg.copyWith(fontWeight: FontWeight.w600),
      ).copyWith(
        foregroundBuilder: spButtonForeground,
        side: WidgetStateProperty.resolveWith(
          (s) => BorderSide(
            color: s.contains(WidgetState.hovered) ||
                    s.contains(WidgetState.pressed)
                ? SpColors.primary
                : SpColors.outlineVariant,
            width: s.contains(WidgetState.hovered) ? 1.6 : 1,
          ),
        ),
        backgroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.hovered)
              ? SpColors.primary.withValues(alpha: 0.06)
              : null,
        ),
        animationDuration: const Duration(milliseconds: 200),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(10)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        textStyle: SpTypography.labelLg.copyWith(fontWeight: FontWeight.w600),
      ).copyWith(foregroundBuilder: spButtonForeground),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        foregroundColor: SpColors.onSurface,
        highlightColor: SpColors.primary.withValues(alpha: 0.08),
      ).copyWith(foregroundBuilder: _iconWiggle),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: SpColors.surfaceContainerLowest,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
      hintStyle: SpTypography.bodyMd.copyWith(color: SpColors.outline),
      labelStyle:
          SpTypography.labelMd.copyWith(color: SpColors.onSurfaceVariant),
      floatingLabelStyle: SpTypography.labelMd.copyWith(
        color: SpColors.primary,
        fontWeight: FontWeight.w700,
      ),
      prefixIconColor: SpColors.outline,
      suffixIconColor: SpColors.outline,
      border: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(14)),
        borderSide: BorderSide(color: SpColors.hairline),
      ),
      enabledBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(14)),
        borderSide: BorderSide(color: SpColors.hairline),
      ),
      disabledBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(14)),
        borderSide: BorderSide(color: SpColors.surfaceVariant),
      ),
      focusedBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(14)),
        borderSide: BorderSide(color: SpColors.primary, width: 1.4),
      ),
      errorBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(14)),
        borderSide: BorderSide(color: SpColors.danger),
      ),
      focusedErrorBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(14)),
        borderSide: BorderSide(color: SpColors.danger, width: 1.4),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: SpColors.onSurface,
      contentTextStyle: SpTypography.bodyMd.copyWith(
        color: SpColors.surfaceContainerLowest,
      ),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(14)),
      ),
      elevation: 4,
      insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: SpColors.surfaceContainerLowest,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(22)),
      ),
      titleTextStyle: SpTypography.titleMd.copyWith(
        color: SpColors.onSurface,
        fontWeight: FontWeight.w700,
      ),
      contentTextStyle: SpTypography.bodyMd.copyWith(
        color: SpColors.onSurfaceVariant,
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: SpColors.surfaceContainerLowest,
      surfaceTintColor: Colors.transparent,
      showDragHandle: false,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: SpColors.surfaceContainerLowest,
      selectedColor: SpColors.primary,
      disabledColor: SpColors.surfaceContainerLow,
      side: const BorderSide(color: SpColors.outlineVariant),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(10)),
      ),
      labelStyle:
          SpTypography.labelMd.copyWith(color: SpColors.onSurfaceVariant),
      secondaryLabelStyle:
          SpTypography.labelMd.copyWith(color: SpColors.onPrimary),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: SpColors.onSurface,
        borderRadius: BorderRadius.circular(8),
      ),
      textStyle: SpTypography.labelSm.copyWith(color: SpColors.onPrimary),
    ),
  );
}

/// Buttons rise under the mouse and sit flat while pressed.
final WidgetStateProperty<double> _hoverLift =
    WidgetStateProperty.resolveWith((s) {
  if (s.contains(WidgetState.disabled) || s.contains(WidgetState.pressed)) {
    return 0;
  }
  return s.contains(WidgetState.hovered) ? 5 : 0;
});

/// Icon buttons: a small turn and grow under the mouse, a squeeze when
/// pressed.
Widget _iconWiggle(
    BuildContext context, Set<WidgetState> states, Widget? child) {
  final pressed = states.contains(WidgetState.pressed);
  final hovered = states.contains(WidgetState.hovered);
  return AnimatedRotation(
    turns: hovered && !pressed ? -0.03 : 0,
    duration: const Duration(milliseconds: 260),
    curve: Curves.easeOutBack,
    child: AnimatedScale(
      scale: pressed
          ? 0.82
          : hovered
              ? 1.15
              : 1,
      duration: Duration(milliseconds: pressed ? 80 : 420),
      curve: pressed ? Curves.easeOut : Curves.elasticOut,
      child: child,
    ),
  );
}
