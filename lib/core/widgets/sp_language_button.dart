import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/generated/app_localizations.dart';
import '../localization/locale_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'sp_motion.dart';

class SpLanguageButton extends ConsumerWidget {
  const SpLanguageButton({super.key, this.large = false});

  /// Bigger, for the top bar of the app pages.
  final bool large;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final locale = ref.watch(localeProvider);

    return PopupMenuButton<String>(
      tooltip: l10n.changeLanguage,
      onSelected: (code) {
        ref.read(localeProvider.notifier).changeLocale(code);
      },
      itemBuilder: (context) => [
        CheckedPopupMenuItem<String>(
          value: 'en',
          checked: locale.languageCode == 'en',
          child: Text(l10n.english),
        ),
        CheckedPopupMenuItem<String>(
          value: 'ar',
          checked: locale.languageCode == 'ar',
          child: Text(l10n.arabic),
        ),
      ],
      child: _LangChip(
        large: large,
        code: locale.languageCode == 'ar' ? 'AR' : 'EN',
      ),
    );
  }
}

/// The "AR / EN" chip: under the mouse the globe turns once, the chip turns
/// green and lifts; the letters flip when the language changes.
class _LangChip extends StatefulWidget {
  const _LangChip({required this.large, required this.code});

  final bool large;
  final String code;

  @override
  State<_LangChip> createState() => _LangChipState();
}

class _LangChipState extends State<_LangChip> {
  bool _hover = false;
  int _plays = 0;

  @override
  Widget build(BuildContext context) {
    final large = widget.large;
    final fg = _hover ? Colors.white : SpColors.primary;
    return MouseRegion(
      onEnter: (_) => setState(() {
        _hover = true;
        _plays++;
      }),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
        transform: Matrix4.translationValues(0, _hover ? -2 : 0, 0),
        margin: const EdgeInsets.symmetric(horizontal: 2),
        padding: large
            ? const EdgeInsets.symmetric(horizontal: 14, vertical: 10)
            : const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: _hover ? SpColors.primary : SpColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(large ? 22 : 12),
          border: Border.all(
            color: _hover ? SpColors.primary : SpColors.outlineVariant,
          ),
          boxShadow: _hover
              ? [
                  BoxShadow(
                    color: SpColors.primary.withValues(alpha: 0.3),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ]
              : const [],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SpIconPlay(
              trigger: _plays,
              motion: SpIconMotion.spin,
              child: Icon(Icons.language, size: large ? 20 : 15, color: fg),
            ),
            SizedBox(width: large ? 6 : 4),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 350),
              transitionBuilder: (c, a) => SizeTransition(
                sizeFactor: a,
                axis: Axis.vertical,
                child: FadeTransition(opacity: a, child: c),
              ),
              child: Text(
                widget.code,
                key: ValueKey(widget.code),
                style: (large ? SpTypography.labelLg : SpTypography.labelSm)
                    .copyWith(color: fg, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
