import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/session/accounts.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/sp_sub_page.dart';
import '../../core/widgets/sp_tatreez.dart';
import '../../l10n/generated/app_localizations.dart';
import '../delivery/application/couriers_controller.dart';
import '../experts/application/experts_controller.dart';
import 'application/vendors_controller.dart';

/// "Sell on SmartPlanet": a company asks to join; an admin approves it.
class VendorRegisterScreen extends ConsumerStatefulWidget {
  const VendorRegisterScreen({super.key});

  @override
  ConsumerState<VendorRegisterScreen> createState() =>
      _VendorRegisterScreenState();
}

class _VendorRegisterScreenState extends ConsumerState<VendorRegisterScreen> {
  final _name = TextEditingController();
  final _contact = TextEditingController();
  final _email = TextEditingController();
  final _city = TextEditingController();
  final _phone = TextEditingController();

  @override
  void dispose() {
    for (final c in [_name, _contact, _email, _city, _phone]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!;
    final email = _email.text.trim().toLowerCase();
    final fields = [_name, _contact, _email, _city, _phone];
    final emailOk = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$').hasMatch(email);
    if (fields.any((c) => c.text.trim().isEmpty) || !emailOk) {
      spSnack(context, l10n.vendorFillAll);
      return;
    }
    final taken = findStaffAccount(
          email: email,
          experts: ref.read(expertsProvider),
          couriers: ref.read(couriersProvider),
          companies: ref.read(companiesProvider),
        ) !=
        null;
    if (taken) {
      spSnack(context, l10n.vendorEmailTaken);
      return;
    }

    ref.read(companiesProvider.notifier).register(
          name: _name.text,
          email: email,
          city: _city.text,
          phone: _phone.text,
          contactName: _contact.text,
        );

    await showDialog<void>(
      context: context,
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
                  size: 60,
                  background: SpPal.green,
                  color: Colors.white,
                ),
                const SizedBox(height: 14),
                Text(
                  l10n.vendorRequestSent(email, kVendorDemoPassword),
                  textAlign: TextAlign.center,
                  style: SpTypography.bodyMd.copyWith(
                    color: SpPal.ink,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 18),
                SpInkButton(
                  label: l10n.gotIt,
                  expand: true,
                  onPressed: () => Navigator.pop(dialogContext),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (mounted) context.go(AppRoutes.signIn);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return SpSubPage(
      eyebrow: l10n.vendorTitle.toUpperCase(),
      title: l10n.vendorSellTitle,
      subtitle: l10n.vendorSellBody,
      pattern: SpTatreezPattern.diamond,
      maxWidth: 560,
      bottomBar: SpInkButton(
        key: const Key('vendor-register-submit'),
        label: l10n.vendorSubmit,
        icon: Icons.send,
        expand: true,
        onPressed: _submit,
      ),
      children: [
        SpInkField(
          controller: _name,
          label: l10n.vendorCompanyName,
          icon: Icons.storefront_outlined,
          autofocus: true,
        ),
        const SizedBox(height: 12),
        SpInkField(
          controller: _contact,
          label: l10n.vendorContact,
          icon: Icons.person_outline,
        ),
        const SizedBox(height: 12),
        SpInkField(
          controller: _email,
          label: l10n.vendorEmail,
          icon: Icons.mail_outline,
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 12),
        SpInkField(
          controller: _city,
          label: l10n.vendorCity,
          icon: Icons.location_city_outlined,
        ),
        const SizedBox(height: 12),
        SpInkField(
          controller: _phone,
          label: l10n.vendorPhone,
          icon: Icons.phone_outlined,
          keyboardType: TextInputType.phone,
        ),
      ],
    );
  }
}
