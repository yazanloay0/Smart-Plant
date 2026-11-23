import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/sp_sub_page.dart';
import '../../core/widgets/sp_tatreez.dart';
import '../../l10n/generated/app_localizations.dart';
import '../store/application/store_controller.dart';
import 'application/coupons.dart';

/// Discount code field in the cart.
class CouponBox extends ConsumerStatefulWidget {
  const CouponBox({super.key, required this.subtotal});

  final double subtotal;

  @override
  ConsumerState<CouponBox> createState() => _CouponBoxState();
}

class _CouponBoxState extends ConsumerState<CouponBox> {
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _apply() {
    final l10n = AppLocalizations.of(context)!;
    final coupon = couponByCode(_code.text);
    if (coupon == null || !coupon.isActive) {
      spSnack(context, l10n.couponInvalid);
      return;
    }
    if (widget.subtotal < coupon.minSubtotal) {
      spSnack(context, l10n.couponMin(formatPrice(coupon.minSubtotal)));
      return;
    }
    ref.read(appliedCouponProvider.notifier).apply(coupon);
    _code.clear();
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final applied = ref.watch(appliedCouponProvider);

    if (applied != null) {
      final stillValid = widget.subtotal >= applied.minSubtotal;
      return Container(
        padding: const EdgeInsets.fromLTRB(12, 6, 4, 6),
        decoration: BoxDecoration(
          color: stillValid ? const Color(0xFFE6EFE3) : const Color(0xFFFBF0DC),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: kSpLine),
        ),
        child: Row(
          children: [
            Icon(
              Icons.local_offer_outlined,
              size: 18,
              color: stillValid ? SpPal.green : SpPal.amber,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    applied.code,
                    style: SpTypography.labelLg.copyWith(
                      color: SpPal.ink,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1,
                    ),
                  ),
                  Text(
                    stillValid
                        ? applied.title.of(context)
                        : l10n.couponMin(formatPrice(applied.minSubtotal)),
                    style: SpTypography.labelSm.copyWith(color: SpPal.muted),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: l10n.couponRemove,
              onPressed: () =>
                  ref.read(appliedCouponProvider.notifier).apply(null),
              icon: const Icon(Icons.close, color: SpPal.red, size: 20),
            ),
          ],
        ),
      );
    }

    return Row(
      children: [
        Expanded(
          child: TextField(
            key: const Key('coupon-input'),
            controller: _code,
            textCapitalization: TextCapitalization.characters,
            onSubmitted: (_) => _apply(),
            style: SpTypography.bodyMd.copyWith(color: SpPal.ink),
            decoration: InputDecoration(
              hintText: l10n.couponHint,
              hintStyle: SpTypography.bodyMd.copyWith(color: SpPal.muted),
              prefixIcon: const Icon(
                Icons.local_offer_outlined,
                color: SpPal.green,
                size: 20,
              ),
              filled: true,
              fillColor: SpPal.card,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Color(0x4D201B16)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: SpPal.green, width: 2),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        SpInkButton(
          key: const Key('coupon-apply'),
          label: l10n.couponApply,
          color: SpPal.card,
          textColor: SpPal.green,
          onPressed: _apply,
        ),
        TextButton(
          onPressed: () => context.push(AppRoutes.offers),
          child: Text(
            l10n.offersSee,
            style: SpTypography.labelMd.copyWith(
              color: SpPal.red,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}

/// Current offers and their codes.
class OffersScreen extends ConsumerWidget {
  const OffersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final active = [
      for (final c in kCoupons)
        if (c.isActive) c,
    ];

    return SpSubPage(
      title: l10n.offersTitle,
      subtitle: l10n.offersSubtitle,
      pattern: SpTatreezPattern.diamond,
      children: [
        for (final c in active)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Container(
              decoration: BoxDecoration(
                color: SpPal.card,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: kSpLine),
              ),
              clipBehavior: Clip.antiAlias,
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Ticket stub with the value.
                    Container(
                      width: 92,
                      color: SpPal.green,
                      alignment: Alignment.center,
                      child: Text(
                        c.percent != null
                            ? '${c.percent}%'
                            : formatPrice(c.amount ?? 0),
                        style: SpTypography.headlineMd.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              c.title.of(context),
                              style: SpTypography.labelLg.copyWith(
                                color: SpPal.ink,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              l10n.offerUntil(
                                MaterialLocalizations.of(context)
                                    .formatMediumDate(c.expires),
                              ),
                              style: SpTypography.labelSm.copyWith(
                                color: SpPal.muted,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(
                                      color: SpPal.ink,
                                      style: BorderStyle.solid,
                                    ),
                                  ),
                                  child: Text(
                                    c.code,
                                    style: SpTypography.labelLg.copyWith(
                                      color: SpPal.ink,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 1.2,
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                TextButton(
                                  key: Key('offer-use-${c.code}'),
                                  onPressed: () {
                                    ref
                                        .read(appliedCouponProvider.notifier)
                                        .apply(c);
                                    spSnack(
                                        context, l10n.couponApplied(c.code));
                                    context.push(AppRoutes.cart);
                                  },
                                  child: Text(
                                    l10n.offerUse,
                                    style: SpTypography.labelLg.copyWith(
                                      color: SpPal.red,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
