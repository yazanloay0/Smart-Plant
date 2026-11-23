import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/localization/locale_provider.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/sp_brand_mark.dart';
import '../../core/widgets/sp_sub_page.dart';
import '../../core/widgets/sp_tatreez.dart';
import '../../l10n/generated/app_localizations.dart';
import 'application/account_controllers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final s = ref.watch(settingsProvider);
    final controller = ref.read(settingsProvider.notifier);
    final lang = ref.watch(localeProvider).languageCode;

    return SpSubPage(
      eyebrow: l10n.settingsEyebrow,
      title: l10n.settingsTitle,
      pattern: SpTatreezPattern.flower,
      children: [
        SpSectionTitle(
          title: l10n.settingsNotifications,
          icon: Icons.notifications_outlined,
        ),
        const SizedBox(height: 10),
        _Group(
          children: [
            _SwitchRow(
              key: const Key('settings-watering'),
              icon: Icons.water_drop_outlined,
              title: l10n.settingsWatering,
              subtitle: l10n.settingsWateringSub,
              value: s.wateringReminders,
              onChanged: (v) =>
                  controller.update((x) => x.copyWith(wateringReminders: v)),
            ),
            _SwitchRow(
              icon: Icons.local_shipping_outlined,
              title: l10n.settingsOrders,
              subtitle: l10n.settingsOrdersSub,
              value: s.orderUpdates,
              onChanged: (v) =>
                  controller.update((x) => x.copyWith(orderUpdates: v)),
            ),
            _SwitchRow(
              icon: Icons.local_offer_outlined,
              iconColor: SpPal.red,
              title: l10n.settingsOffers,
              subtitle: l10n.settingsOffersSub,
              value: s.offers,
              onChanged: (v) => controller.update((x) => x.copyWith(offers: v)),
            ),
          ],
        ),
        const SizedBox(height: 22),
        SpSectionTitle(title: l10n.language, icon: Icons.language),
        const SizedBox(height: 10),
        _Segmented(
          options: [('ar', l10n.arabic), ('en', l10n.english)],
          selected: lang,
          onSelect: (code) =>
              ref.read(localeProvider.notifier).changeLocale(code),
        ),
        const SizedBox(height: 22),
        SpSectionTitle(
          title: l10n.settingsTemperature,
          icon: Icons.thermostat_outlined,
        ),
        const SizedBox(height: 10),
        _Segmented(
          options: const [('c', '°C'), ('f', '°F')],
          selected: s.celsius ? 'c' : 'f',
          onSelect: (v) =>
              controller.update((x) => x.copyWith(celsius: v == 'c')),
        ),
        const SizedBox(height: 28),
        SpEmbroideredPanel(
          child: Column(
            children: [
              const SpBrandMark(height: 40),
              const SizedBox(height: 8),
              Text(
                l10n.settingsVersion('1.0.0'),
                style: SpTypography.labelMd.copyWith(color: SpPal.muted),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.helpTagline,
                textAlign: TextAlign.center,
                style: SpTypography.bodyMd.copyWith(color: SpPal.muted),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: spInkCard(shadow: spHardShadow(context, 3)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                thickness: 1,
                color: SpPal.ink.withValues(alpha: 0.15),
              ),
            children[i],
          ],
        ],
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    this.iconColor = SpPal.green,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(!value),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            SpIconBadge(icon: icon, color: iconColor),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: SpTypography.labelLg.copyWith(
                      color: SpPal.ink,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: SpTypography.labelMd.copyWith(
                      color: SpPal.muted,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            Switch(
              value: value,
              onChanged: onChanged,
              activeThumbColor: Colors.white,
              activeTrackColor: SpPal.green,
              inactiveThumbColor: SpPal.ink,
              inactiveTrackColor: SpPal.stone,
              trackOutlineColor: const WidgetStatePropertyAll(SpPal.ink),
            ),
          ],
        ),
      ),
    );
  }
}

/// Two or more ink buttons in a row, one selected.
class _Segmented extends StatelessWidget {
  const _Segmented({
    required this.options,
    required this.selected,
    required this.onSelect,
  });

  final List<(String, String)> options;
  final String selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final (i, (value, label)) in options.indexed) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(
            child: SpInkButton(
              label: label,
              expand: true,
              color: value == selected ? SpPal.green : SpPal.card,
              textColor: value == selected ? Colors.white : SpPal.ink,
              icon: value == selected ? Icons.check : null,
              onPressed: () => onSelect(value),
            ),
          ),
        ],
      ],
    );
  }
}
