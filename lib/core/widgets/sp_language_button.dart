import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/generated/app_localizations.dart';
import '../localization/locale_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

class SpLanguageButton extends ConsumerWidget {
  const SpLanguageButton({super.key});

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
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: SpColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: SpColors.outlineVariant),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.language,
              size: 15,
              color: SpColors.primary,
            ),
            const SizedBox(width: 4),
            Text(
              locale.languageCode == 'ar' ? 'AR' : 'EN',
              style: SpTypography.labelSm.copyWith(
                color: SpColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
