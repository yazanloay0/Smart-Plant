import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/geo/places.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/sp_sub_page.dart';
import '../../core/widgets/sp_tatreez.dart';
import '../delivery/delivery_map.dart';
import '../../l10n/generated/app_localizations.dart';
import '../orders/application/order_errors.dart';
import 'application/account_controllers.dart';
import 'address_form.dart';

class AddressesScreen extends ConsumerWidget {
  const AddressesScreen({super.key});

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final saved = await showAddressForm(context, ref);
    if (saved != null && context.mounted) spSnack(context, l10n.addressSaved);
  }

  Future<void> _edit(BuildContext context, WidgetRef ref, Address a) async {
    final l10n = AppLocalizations.of(context)!;
    final saved = await showAddressForm(context, ref, editing: a);
    if (saved != null && context.mounted) spSnack(context, l10n.addressSaved);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final book = ref.watch(addressesProvider);
    final controller = ref.read(addressesProvider.notifier);
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    String t(String en, String a) => ar ? a : en;

    Future<void> check(Future<String?> saving) async {
      final error = await saving;
      if (error != null && context.mounted) {
        spSnack(context, orderErrorText(context, error));
      }
    }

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
                              (a.label.contains('العمل') || a.label.contains('شغل'))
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
                            '${a.street}\n${cityName(a.city, arabic: ar)} · ${ltr(a.phone)}',
                            style: SpTypography.labelMd.copyWith(
                              color: SpPal.muted,
                              fontWeight: FontWeight.w500,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 8),
                          // Whether the courier has the exact door.
                          InkWell(
                            key: Key('address-pin-${a.id}'),
                            borderRadius: BorderRadius.circular(8),
                            onTap: () => _edit(context, ref, a),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 2),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    a.location != null
                                        ? Icons.location_on
                                        : Icons.location_off_outlined,
                                    size: 16,
                                    color: a.location != null
                                        ? SpPal.green
                                        : SpPal.amber,
                                  ),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      a.location != null
                                          ? t('Pinned on the map · move it',
                                              'محدد على الخريطة · تغيير الموقع')
                                          : t('Not on the map yet · pin it',
                                              'غير محدد على الخريطة · حدّده الآن'),
                                      style: SpTypography.labelMd.copyWith(
                                        color: a.location != null
                                            ? SpPal.green
                                            : SpPal.amber,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (a.location != null) ...[
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: DeliveryMap(
                                key: ValueKey('mini-${a.id}-${a.location}'),
                                height: 120,
                                zoom: 15,
                                interactive: false,
                                showWarehouse: false,
                                pins: [
                                  MapPin(
                                    point: a.location!,
                                    kind: MapPinKind.customer,
                                  ),
                                ],
                              ),
                            ),
                          ],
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
                      onSelected: (v) => switch (v) {
                        'edit' => _edit(context, ref, a),
                        'default' => check(controller.setDefault(a.id)),
                        _ => check(controller.remove(a.id)),
                      },
                      itemBuilder: (_) => [
                        PopupMenuItem(
                          value: 'edit',
                          child: Text(t('Edit / move on map',
                              'تعديل / تغيير الموقع على الخريطة')),
                        ),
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
