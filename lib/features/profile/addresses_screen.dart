import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:latlong2/latlong.dart';

import '../../core/geo/places.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/sp_sub_page.dart';
import '../../core/widgets/sp_tatreez.dart';
import '../../l10n/generated/app_localizations.dart';
import '../delivery/delivery_map.dart';
import 'application/account_controllers.dart';

class AddressesScreen extends ConsumerWidget {
  const AddressesScreen({super.key});

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final profile = ref.read(profileProvider);
    final label = TextEditingController();
    final city = TextEditingController(text: profile.city);
    final street = TextEditingController();
    final phone = TextEditingController(text: profile.phone);
    LatLng? pin;

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: SpPal.paper,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        side: BorderSide(color: Color(0x4D201B16)),
      ),
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            16,
            20,
            20 + MediaQuery.viewInsetsOf(sheetContext).bottom,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SpTatreezBand.subtle(cell: 2),
                const SizedBox(height: 14),
                Text(
                  l10n.addressAdd,
                  style: SpTypography.titleMd.copyWith(
                    color: SpPal.ink,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 14),
                SpInkField(
                  controller: label,
                  label: l10n.addressLabel,
                  hint: l10n.addressLabelHint,
                  icon: Icons.bookmark_outline,
                  autofocus: true,
                ),
                const SizedBox(height: 12),
                SpInkField(
                  controller: city,
                  label: l10n.addressCity,
                  hint: l10n.addressCityHint,
                  icon: Icons.location_city_outlined,
                ),
                const SizedBox(height: 12),
                SpInkField(
                  controller: street,
                  label: l10n.addressStreet,
                  hint: l10n.addressStreetHint,
                  icon: Icons.signpost_outlined,
                ),
                const SizedBox(height: 12),
                SpInkField(
                  controller: phone,
                  label: l10n.addressPhone,
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Icon(
                      pin == null
                          ? Icons.touch_app_outlined
                          : Icons.check_circle,
                      size: 18,
                      color: pin == null ? SpPal.muted : SpPal.green,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        pin == null
                            ? l10n.addressPickOnMap
                            : l10n.addressPinSet,
                        style: SpTypography.labelMd.copyWith(
                          color: pin == null ? SpPal.muted : SpPal.green,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                DeliveryMap(
                  key: ValueKey(pin == null),
                  height: 220,
                  pins: [
                    MapPin(
                      point: pin ?? centerFor(city.text),
                      kind: MapPinKind.customer,
                    ),
                  ],
                  onTap: (p) => setSheet(() => pin = p),
                ),
                const SizedBox(height: 18),
                SpInkButton(
                  key: const Key('address-save'),
                  label: l10n.addressSave,
                  expand: true,
                  onPressed: () {
                    final fields = [label, city, street, phone];
                    if (fields.any((c) => c.text.trim().isEmpty)) {
                      spSnack(sheetContext, l10n.addressFillAll);
                      return;
                    }
                    Navigator.pop(sheetContext, true);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (saved == true) {
      ref.read(addressesProvider.notifier).add(
            label: label.text.trim(),
            city: city.text.trim(),
            street: street.text.trim(),
            phone: phone.text.trim(),
            location: pin,
          );
      if (context.mounted) spSnack(context, l10n.addressSaved);
    }
    for (final c in [label, city, street, phone]) {
      c.dispose();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final book = ref.watch(addressesProvider);
    final controller = ref.read(addressesProvider.notifier);

    return SpSubPage(
      eyebrow: l10n.addressesEyebrow,
      title: l10n.addressesTitle,
      bottomBar: SpInkButton(
        key: const Key('address-add'),
        label: l10n.addressAdd,
        icon: Icons.add_location_alt_outlined,
        expand: true,
        onPressed: () => _add(context, ref),
      ),
      children: [
        if (book.addresses.isEmpty)
          SpEmptyState(
            icon: Icons.location_off_outlined,
            title: l10n.addressesEmptyTitle,
            body: l10n.addressesEmptyBody,
          )
        else
          for (final a in book.addresses)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: spInkCard(
                  color: a.id == book.defaultId ? SpPal.stone : SpPal.card,
                  shadow: spHardShadow(context, 3),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SpIconBadge(
                      icon: a.label.toLowerCase().contains('work') ||
                              a.label.contains('شغل')
                          ? Icons.work_outline
                          : Icons.home_outlined,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  a.label,
                                  style: SpTypography.labelLg.copyWith(
                                    color: SpPal.ink,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                              if (a.id == book.defaultId) ...[
                                const SizedBox(width: 8),
                                SpInkChip(
                                  label: l10n.addressDefault,
                                  color: SpPal.green,
                                  textColor: Colors.white,
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${a.street}\n${a.city} · ${ltr(a.phone)}',
                            style: SpTypography.labelMd.copyWith(
                              color: SpPal.muted,
                              fontWeight: FontWeight.w500,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    PopupMenuButton<String>(
                      color: SpPal.card,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                        side: const BorderSide(color: Color(0x4D201B16)),
                      ),
                      icon: const Icon(Icons.more_vert, color: SpPal.ink),
                      onSelected: (v) => v == 'default'
                          ? controller.setDefault(a.id)
                          : controller.remove(a.id),
                      itemBuilder: (_) => [
                        if (a.id != book.defaultId)
                          PopupMenuItem(
                            value: 'default',
                            child: Text(l10n.addressMakeDefault),
                          ),
                        PopupMenuItem(
                          value: 'delete',
                          child: Text(
                            l10n.addressDelete,
                            style: const TextStyle(color: SpPal.red),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
      ],
    );
  }
}
