import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/geo/places.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/sp_sub_page.dart';
import '../../core/widgets/sp_tatreez.dart';
import '../../l10n/generated/app_localizations.dart';
import '../delivery/application/couriers_controller.dart';
import '../delivery/courier_dashboard_screen.dart';
import '../delivery/delivery_map.dart';
import '../orders/application/orders_controller.dart';
import '../profile/edit_profile_screen.dart';
import '../store/application/store_controller.dart';
import '../vendors/application/vendors_controller.dart';
import '../store/application/product_errors.dart';
import '../orders/application/order_errors.dart';
import 'package:image_picker/image_picker.dart';
import '../vendors/vendor_orders.dart';
import '../../core/widgets/sp_image.dart';

/// Chip on an order: who delivers it, or a menu to pick a courier.
class CourierAssignButton extends ConsumerWidget {
  const CourierAssignButton({super.key, required this.order});

  final Order order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final couriers = ref.watch(couriersProvider);
    final controller = ref.read(couriersProvider.notifier);
    final current = controller.byId(order.courierId);
    final suggested = controller.suggestFor(order.address.city);
    final canChange = order.status == OrderStatus.processing;

    final chip = SpInkChip(
      icon: current == null ? Icons.person_add_alt : Icons.two_wheeler,
      iconColor: current == null ? Colors.white : SpPal.red,
      color: current == null ? SpPal.red : SpPal.stone,
      textColor: current == null ? Colors.white : SpPal.ink,
      label: current == null
          ? l10n.adminAssign
          : '${current.name.of(context)}${canChange ? ' ▾' : ''}',
    );
    if (!canChange) return chip;

    return PopupMenuButton<String>(
      key: Key('assign-${order.id}'),
      tooltip: l10n.adminAssign,
      color: SpPal.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: Color(0x4D201B16)),
      ),
      onSelected: (id) async {
        final orders = ref.read(ordersProvider.notifier);
        final error =
            await orders.assignCourier(order.id, id == '-' ? null : id);
        if (!context.mounted) return;
        if (error != null) {
          spSnack(context, orderErrorText(context, error));
          return;
        }
        if (id == '-') return;
        spSnack(
          context,
          l10n.adminAssigned(order.id, controller.byId(id)!.name.of(context)),
        );
      },
      itemBuilder: (_) => [
        for (final c in couriers)
          PopupMenuItem(
            value: c.id,
            enabled: c.onShift,
            child: Row(
              children: [
                Icon(
                  Icons.two_wheeler,
                  size: 18,
                  color: c.onShift ? SpPal.green : SpPal.muted,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(l10n.adminAssignTo(c.name.of(context))),
                      Text(
                        !c.onShift
                            ? l10n.adminOffShift
                            : c.id == suggested?.id
                                ? l10n.adminSuggested(cityIn(context, order.address.city))
                                : c.zoneName.of(context),
                        style: SpTypography.labelSm.copyWith(
                          color:
                              c.id == suggested?.id ? SpPal.green : SpPal.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        if (current != null)
          PopupMenuItem(
            value: '-',
            child: Text(
              l10n.adminUnassign,
              style: const TextStyle(color: SpPal.red),
            ),
          ),
      ],
      child: chip,
    );
  }
}

class AdminDeliverySection extends ConsumerWidget {
  const AdminDeliverySection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final orders = ref.watch(ordersProvider);
    final couriers = ref.watch(couriersProvider);
    final active = [
      for (final o in orders)
        if (o.status == OrderStatus.processing ||
            o.status == OrderStatus.shipped)
          o,
    ];
    final waiting = [
      for (final o in active)
        if (o.needsCourier) o,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SpSectionTitle(title: l10n.adminLiveMap, icon: Icons.map_outlined),
        const SizedBox(height: 10),
        DeliveryMap(
          height: 340,
          pins: [
            for (final o in active)
              MapPin(
                point: o.destination,
                kind: MapPinKind.customer,
                label: '${o.id} · ${cityIn(context, o.address.city)}',
              ),
          ],
        ),
        const SizedBox(height: 24),
        SpSectionTitle(
          title: l10n.adminCouriers,
          icon: Icons.groups_outlined,
        ),
        const SizedBox(height: 10),
        for (final c in couriers)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _CourierRow(
              courier: c,
              orders: [
                for (final o in active)
                  if (o.courierId == c.id) o,
              ],
            ),
          ),
        const SizedBox(height: 18),
        SpSectionTitle(
          title: l10n.adminNeedsCourier,
          icon: Icons.person_add_alt,
        ),
        const SizedBox(height: 10),
        if (waiting.isEmpty)
          Text(
            l10n.adminActiveDeliveries(0),
            style: SpTypography.bodyMd.copyWith(color: SpPal.muted),
          )
        else
          for (final o in waiting)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: spInkCard(shadow: spHardShadow(context, 2)),
                child: Row(
                  children: [
                    SpPhoto(asset: o.items.first.imageAsset, size: 46),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${ltr(o.id)} · ${o.customerName}',
                            style: SpTypography.labelLg.copyWith(
                              color: SpPal.ink,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          Text(
                            '${o.address.street}, ${cityIn(context, o.address.city)}',
                            style: SpTypography.labelSm.copyWith(
                              color: SpPal.muted,
                            ),
                          ),
                          OrderReadyLine(order: o),
                          if (MediaQuery.sizeOf(context).width < 600) ...[
                            const SizedBox(height: 8),
                            CourierAssignButton(order: o),
                          ],
                        ],
                      ),
                    ),
                    if (MediaQuery.sizeOf(context).width >= 600)
                      CourierAssignButton(order: o),
                  ],
                ),
              ),
            ),
      ],
    );
  }
}

class _CourierRow extends StatelessWidget {
  const _CourierRow({required this.courier, required this.orders});

  final Courier courier;
  final List<Order> orders;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final c = courier;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: spInkCard(
        color: c.onShift ? SpPal.card : SpPal.stone,
        shadow: spHardShadow(context, 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SpAvatarArch(
                initials: c.name
                    .of(context)
                    .split(' ')
                    .take(2)
                    .map((p) => p.substring(0, 1))
                    .join(),
                size: 46,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      c.name.of(context),
                      style: SpTypography.labelLg.copyWith(
                        color: SpPal.ink,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      '${c.vehicle.of(context)} · ${c.zoneName.of(context)}',
                      style: SpTypography.labelSm.copyWith(color: SpPal.red),
                    ),
                    Text(
                      '${c.email} · ${ltr(c.phone)}',
                      style: SpTypography.labelSm.copyWith(color: SpPal.muted),
                    ),
                  ],
                ),
              ),
              SpInkChip(
                icon: Icons.circle,
                iconColor: c.onShift ? SpPal.green : SpPal.muted,
                label: c.onShift ? l10n.courierOnShift : l10n.adminOffShift,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            l10n.adminActiveDeliveries(orders.length),
            style: SpTypography.labelMd.copyWith(
              color: SpPal.ink,
              fontWeight: FontWeight.w700,
            ),
          ),
          for (final o in orders)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                children: [
                  Icon(
                    o.status == OrderStatus.shipped
                        ? Icons.two_wheeler
                        : Icons.inventory_2_outlined,
                    size: 16,
                    color: o.status == OrderStatus.shipped
                        ? SpPal.red
                        : SpPal.amber,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${ltr(o.id)} · ${cityIn(context, o.address.city)} · '
                      '${deliveryStageLabel(l10n, o)}',
                      style: SpTypography.labelSm.copyWith(color: SpPal.ink),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Admin "Companies" section: approve companies and their new products.
class AdminCompaniesSection extends ConsumerWidget {
  const AdminCompaniesSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final companies = ref.watch(companiesProvider);
    final products = ref.watch(storeControllerProvider).products;
    final store = ref.read(storeControllerProvider.notifier);
    final pending = [
      for (final p in products)
        if (!p.approved) p,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SpSectionTitle(
          title: l10n.adminPendingProducts,
          icon: Icons.fact_check_outlined,
        ),
        const SizedBox(height: 10),
        if (pending.isEmpty)
          Text(
            l10n.adminNoPendingProducts,
            style: SpTypography.bodyMd.copyWith(color: SpPal.muted),
          )
        else
          for (final p in pending)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: spInkCard(
                  color: const Color(0xFFFBF0DC),
                  shadow: spHardShadow(context, 2),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        SpPhoto(asset: p.imageAsset, size: 50),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${p.name} · ${p.priceLabel}',
                                style: SpTypography.labelLg.copyWith(
                                  color: SpPal.ink,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              Text(
                                l10n.adminByCompany(p.nursery),
                                style: SpTypography.labelSm.copyWith(
                                  color: SpPal.red,
                                ),
                              ),
                              if (p.description.of(context).isNotEmpty)
                                Text(
                                  p.description.of(context),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: SpTypography.labelSm.copyWith(
                                    color: SpPal.muted,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        SpInkButton(
                          label: l10n.adminReject,
                          color: SpPal.card,
                          textColor: SpPal.red,
                          onPressed: () async {
                            final e = await store.removeProduct(p.id);
                            if (e != null && context.mounted) {
                              spSnack(context, productErrorText(context, e));
                            }
                          },
                        ),
                        const SizedBox(width: 10),
                        SpInkButton(
                          key: Key('approve-product-${p.id}'),
                          label: l10n.adminApprove,
                          icon: Icons.check,
                          onPressed: () async {
                            final e = await store.setApproved(p.id, true);
                            if (e != null && context.mounted) {
                              spSnack(context, productErrorText(context, e));
                            }
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        const SizedBox(height: 22),
        SpSectionTitle(
          title: l10n.adminCompanies,
          icon: Icons.storefront_outlined,
        ),
        const SizedBox(height: 10),
        for (final c in companies)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: spInkCard(
                color: c.approved ? SpPal.card : const Color(0xFFFBF0DC),
                shadow: spHardShadow(context, 2),
              ),
              child: Row(
                children: [
                  _CompanyLogo(company: c),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          c.name,
                          style: SpTypography.labelLg.copyWith(
                            color: SpPal.ink,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          '${c.contactName} · ${cityIn(context, c.city)} · ${c.email}',
                          style: SpTypography.labelSm.copyWith(
                            color: SpPal.muted,
                          ),
                        ),
                        Text(
                          '${l10n.adminCompanyProducts(products.where((p) => p.nursery == c.name).length)} · '
                          '${l10n.adminCommission(formatPrice(_commissionFrom(ref, c.name, products)))}',
                          style: SpTypography.labelMd.copyWith(
                            color: SpPal.green,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SpInkButton(
                    key: Key('approve-company-${c.id}'),
                    label: c.approved ? l10n.adminHide : l10n.adminApprove,
                    color: c.approved ? SpPal.card : SpPal.green,
                    textColor: c.approved ? SpPal.red : Colors.white,
                    onPressed: () => ref
                        .read(companiesProvider.notifier)
                        .setApproved(c.id, !c.approved),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// SmartPlanet's earned commission on a company's items in delivered orders.
double _commissionFrom(
  WidgetRef ref,
  String companyName,
  List<StoreProduct> products,
) {
  final ids = {
    for (final p in products)
      if (p.nursery == companyName) p.id,
  };
  var sales = 0.0;
  for (final o in ref.watch(ordersProvider)) {
    if (o.status != OrderStatus.delivered) continue;
    for (final i in o.items) {
      if (ids.contains(i.productId)) sales += i.total;
    }
  }
  return sales * kCommissionRate;
}

class _CompanyLogo extends ConsumerWidget {
  const _CompanyLogo({required this.company});

  final Company company;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    return Tooltip(
      message: ar ? 'رفع شعار الشركة' : 'Upload the company logo',
      child: InkWell(
        key: Key('company-logo-${company.id}'),
        customBorder: const CircleBorder(),
        onTap: () async {
          final picked = await ImagePicker().pickImage(
            source: ImageSource.gallery,
            maxWidth: 512,
          );
          if (picked == null) return;
          final error = await ref
              .read(companiesProvider.notifier)
              .setLogo(company.id, await picked.readAsBytes());
          if (context.mounted) {
            spSnack(
              context,
              error == null
                  ? (ar ? 'تم حفظ الشعار.' : 'Logo saved.')
                  : (ar ? 'تعذّر حفظ الشعار.' : 'The logo was not saved.'),
            );
          }
        },
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: SpPal.card,
                shape: BoxShape.circle,
                border: Border.all(color: kSpLine),
              ),
              clipBehavior: Clip.antiAlias,
              child: company.logo == null
                  ? const Icon(Icons.storefront_outlined, color: SpPal.green)
                  : spImage(company.logo!, fit: BoxFit.cover),
            ),
            const PositionedDirectional(
              bottom: -2,
              end: -2,
              child: CircleAvatar(
                radius: 10,
                backgroundColor: SpPal.green,
                child: Icon(Icons.photo_camera, size: 11, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
