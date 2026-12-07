import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/sp_sub_page.dart';
import '../../core/widgets/sp_tatreez.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../core/session/session_provider.dart';
import '../profile/application/account_controllers.dart';
import '../store/application/store_controller.dart';
import 'application/coupons.dart';
import 'application/orders_controller.dart';
import 'application/order_errors.dart';
import '../profile/address_form.dart';
import '../../core/geo/places.dart';
import 'orders_sheet.dart';
import '../../core/widgets/sp_motion.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  String? _addressId;

  /// New address without leaving checkout; it becomes the one used.
  Future<void> _newAddress() async {
    final a = await showAddressForm(context, ref, makeDefault: true);
    if (a != null && mounted) setState(() => _addressId = null);
  }

  PaymentMethod _payment = PaymentMethod.cashOnDelivery;
  bool _placing = false;

  Future<void> _placeOrder(Address? address) async {
    final l10n = AppLocalizations.of(context)!;
    if (address == null) {
      spSnack(context, l10n.checkoutNeedAddress);
      return;
    }
    final lines = ref.read(storeControllerProvider).cartLines;
    if (lines.isEmpty) return;

    if (_placing) return;
    setState(() => _placing = true);
    final (placed, error) = await ref.read(ordersProvider.notifier).placeOrder(
          customerName: ref.read(sessionProvider).name,
          coupon: ref.read(cartOfferProvider),
          lines: lines,
          address: address,
          payment: _payment,
        );
    if (!mounted) return;
    setState(() => _placing = false);
    if (placed == null) {
      spSnack(context, orderErrorText(context, error ?? ''));
      return;
    }
    final order = placed;

    final goToOrders = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: SpEmbroideredPanel(
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SpIconBadge(
                  icon: Icons.check_rounded,
                  size: 64,
                  background: SpPal.green,
                  color: Colors.white,
                ),
                const SizedBox(height: 14),
                Text(
                  l10n.orderPlacedTitle,
                  style: SpTypography.headlineMd.copyWith(
                    color: SpPal.ink,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.orderPlacedBody(order.id),
                  textAlign: TextAlign.center,
                  style: SpTypography.bodyMd.copyWith(
                    color: SpPal.muted,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 14),
                const SpTatreezBand.subtle(cell: 2),
                const SizedBox(height: 18),
                SpInkButton(
                  key: const Key('order-placed-view'),
                  label: l10n.orderPlacedView,
                  expand: true,
                  onPressed: () => Navigator.pop(dialogContext, true),
                ),
                const SizedBox(height: 10),
                SpInkButton(
                  label: l10n.orderPlacedContinue,
                  color: SpPal.card,
                  textColor: SpPal.ink,
                  expand: true,
                  onPressed: () => Navigator.pop(dialogContext, false),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (!mounted) return;
    final overlay = Navigator.of(context, rootNavigator: true).overlay!;
    context.go(AppRoutes.home);
    // The new order in the quick panel, over the home page (once this page
    // is gone).
    if (goToOrders == true) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (overlay.mounted) showMyOrders(overlay.context);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final store = ref.watch(storeControllerProvider);
    final book = ref.watch(addressesProvider);
    final lines = store.cartLines;
    final subtotal = store.cartTotal;
    final delivery = deliveryFeeFor(subtotal);
    final coupon = ref.watch(cartOfferProvider);
    final discount = coupon?.discountOn(subtotal) ?? 0;

    Address? selected = book.defaultAddress;
    for (final a in book.addresses) {
      if (a.id == _addressId) selected = a;
    }

    return SpSubPage(
      maxWidth: 1320,
      eyebrow: l10n.checkoutEyebrow,
      title: l10n.checkoutTitle,
      pattern: SpTatreezPattern.diamond,
      bottomBar: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.cartTotal,
                  style: SpTypography.labelMd.copyWith(color: SpPal.muted),
                ),
                Text(
                  formatPrice(subtotal - discount + delivery),
                  style: SpTypography.headlineMd.copyWith(
                    color: SpPal.ink,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
          SpInkButton(
            key: const Key('checkout-place'),
            label: l10n.checkoutPlace,
            icon: Icons.check_rounded,
            onPressed:
                lines.isEmpty || _placing ? null : () => _placeOrder(selected),
          ),
        ],
      ),
      children: [
        // Wide screens: where and how on one side, the order on the other.
        LayoutBuilder(builder: (context, box) {
          final form = <Widget>[
            SpSectionTitle(
              title: l10n.checkoutAddress,
              icon: Icons.location_on_outlined,
              trailing: TextButton(
                onPressed: _newAddress,
                child: Text(
                  l10n.checkoutAddAddress,
                  style: SpTypography.labelLg.copyWith(
                    color: SpPal.red,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            if (book.addresses.isEmpty)
              SpInkButton(
                label: l10n.checkoutAddAddress,
                icon: Icons.add_location_alt_outlined,
                color: SpPal.card,
                textColor: SpPal.green,
                expand: true,
                onPressed: _newAddress,
              )
            else
              for (final a in book.addresses)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _ChoiceCard(
                    selected: a.id == selected?.id,
                    icon: Icons.home_outlined,
                    title: a.label,
                    subtitle:
                        '${a.street} · ${cityName(a.city, arabic: Localizations.localeOf(context).languageCode == 'ar')}\n${ltr(a.phone)}',
                    onTap: () => setState(() => _addressId = a.id),
                  ),
                ),
            const SizedBox(height: 18),
            SpSectionTitle(
              title: l10n.checkoutPayment,
              icon: Icons.payments_outlined,
            ),
            const SizedBox(height: 10),
            _ChoiceCard(
              selected: _payment == PaymentMethod.cashOnDelivery,
              icon: Icons.payments_outlined,
              title: l10n.payCash,
              subtitle: l10n.payCashSub,
              onTap: () =>
                  setState(() => _payment = PaymentMethod.cashOnDelivery),
            ),
            const SizedBox(height: 10),
            _ChoiceCard(
              selected: _payment == PaymentMethod.cardOnDelivery,
              icon: Icons.credit_card,
              title: l10n.payCard,
              subtitle: l10n.payCardSub,
              onTap: () =>
                  setState(() => _payment = PaymentMethod.cardOnDelivery),
            ),
          ];
          final summary = SpEmbroideredPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SpSectionTitle(
                  title: l10n.checkoutItems,
                  icon: Icons.shopping_bag_outlined,
                ),
                const SizedBox(height: 10),
                for (final line in lines)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        SpPhoto(asset: line.product.imageAsset, size: 40),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            '${line.title}  ×${line.quantity}',
                            style: SpTypography.bodyMd.copyWith(
                              color: SpPal.ink,
                            ),
                          ),
                        ),
                        Text(
                          formatPrice(line.total),
                          style: SpTypography.labelLg.copyWith(
                            color: SpPal.ink,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                Divider(color: SpPal.ink.withValues(alpha: 0.3)),
                SpSummaryRow(
                  label: l10n.cartSubtotal,
                  value: formatPrice(subtotal),
                ),
                if (discount > 0)
                  SpSummaryRow(
                    label: coupon!.title.of(context),
                    value: '-${formatPrice(discount)}',
                    valueColor: SpPal.green,
                  ),
                SpSummaryRow(
                  label: l10n.cartDelivery,
                  value: delivery == 0 ? l10n.cartFree : formatPrice(delivery),
                  valueColor: delivery == 0 ? SpPal.green : SpPal.ink,
                ),
                SpSummaryRow(
                  label: l10n.cartTotal,
                  value: formatPrice(subtotal - discount + delivery),
                  bold: true,
                ),
              ],
            ),
          );
          if (box.maxWidth < 900) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [...form, const SizedBox(height: 18), summary],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 6,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: form,
                ),
              ),
              const SizedBox(width: 28),
              Expanded(flex: 5, child: summary),
            ],
          );
        }),
      ],
    );
  }
}

/// Selectable ink card with a radio mark.
class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({
    required this.selected,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final bool selected;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SpPress(
        child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Ink(
        padding: const EdgeInsets.all(14),
        decoration: spInkCard(
          color: selected ? SpPal.stone : SpPal.card,
          width: selected ? 2 : 1.5,
          shadow: selected ? spHardShadow(context, 3) : null,
        ),
        child: Row(
          children: [
            SpIconBadge(icon: icon, size: 40),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: SpTypography.labelLg.copyWith(
                      color: SpPal.ink,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: SpTypography.labelMd.copyWith(
                      color: SpPal.muted,
                      fontWeight: FontWeight.w500,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: selected ? SpPal.green : SpPal.muted,
            ),
          ],
        ),
      ),
    ));
  }
}
