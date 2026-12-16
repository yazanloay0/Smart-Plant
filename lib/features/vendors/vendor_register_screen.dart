import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../core/geo/device_location.dart';
import '../../core/geo/places.dart';
import '../../core/router/app_router.dart';
import '../../core/session/accounts.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/sp_sub_page.dart';
import '../auth/presentation/widgets/auth_brand_panel.dart';
import '../auth/presentation/widgets/auth_form_kit.dart';
import '../../core/widgets/sp_tatreez.dart';
import '../../l10n/generated/app_localizations.dart';
import '../delivery/application/couriers_controller.dart';
import '../delivery/delivery_map.dart';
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
  final _phone = TextEditingController();
  final _password = TextEditingController();
  bool _sending = false;

  /// Which of the three steps is showing, and why it can't move on.
  int _step = 0;
  String? _error;
  bool _hidePassword = true;

  /// City (English name, as stored) and the shop's pin on the map.
  String? _city;
  LatLng? _pin;

  /// Bumped to move the map to the city or the device location.
  int _camera = 0;
  bool _locating = false;
  String? _locateError;

  String _t(String en, String ar) =>
      Localizations.localeOf(context).languageCode == 'ar' ? ar : en;

  @override
  void dispose() {
    for (final c in [_name, _contact, _email, _phone, _password]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!;
    final email = _email.text.trim().toLowerCase();
    for (var step = 0; step < 3; step++) {
      final problem = _stepProblem(step);
      if (problem != null) {
        setState(() {
          _step = step;
          _error = problem;
        });
        return;
      }
    }
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    if (_sending) return;
    setState(() => _sending = true);
    final error = await ref.read(companiesProvider.notifier).registerOnline(
          name: _name.text,
          email: email,
          password: _password.text,
          city: _city!,
          phone: _phone.text,
          contactName: _contact.text,
          lat: _pin!.latitude,
          lng: _pin!.longitude,
        );
    if (!mounted) return;
    setState(() => _sending = false);
    if (error != null) {
      spSnack(
        context,
        switch (error) {
          'email_taken' => l10n.vendorEmailTaken,
          'bad_pin' => ar
              ? 'يجب أن يكون الموقع داخل فلسطين.'
              : 'The pin must be in Palestine.',
          'name_taken' => ar
              ? 'توجد شركة مسجّلة بهذا الاسم.'
              : 'A company with this name exists.',
          'network' => ar
              ? 'تعذّر الاتصال بالخادم. يرجى المحاولة بعد قليل.'
              : 'Could not reach the server. Try again.',
          _ => l10n.vendorFillAll,
        },
      );
      return;
    }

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

  /// "Use my location": asks the device, then pins it and picks the city.
  Future<void> _useMyLocation() async {
    setState(() {
      _locating = true;
      _locateError = null;
    });
    try {
      final p = await deviceLocation();
      if (!mounted) return;
      if (!nearOurCities(p)) {
        setState(() {
          _locating = false;
          _locateError = _t(
              'Your device is far from our cities. Tap the map instead.',
              'موقع جهازك بعيد عن مدننا. اضغطوا على الخريطة بدلاً من ذلك.');
        });
        return;
      }
      setState(() {
        _locating = false;
        _pin = p;
        _city = nearestCity(p);
        _camera++;
      });
    } on DeviceLocationException {
      if (!mounted) return;
      setState(() {
        _locating = false;
        _locateError = _t(
            'Could not get your location. Allow it in the browser, or tap the map.',
            'تعذّر تحديد موقعك. اسمحوا بذلك من المتصفح، أو اضغطوا على الخريطة.');
      });
    }
  }

  /// What is missing in [step], or null when it is complete.
  String? _stepProblem(int step) {
    final l10n = AppLocalizations.of(context)!;
    switch (step) {
      case 0:
        if (_name.text.trim().isEmpty ||
            _phone.text.trim().isEmpty ||
            _city == null) {
          return _t('Fill in the company name, city and phone.',
              'يرجى تعبئة اسم الشركة والمدينة ورقم الهاتف.');
        }
      case 1:
        final email = _email.text.trim().toLowerCase();
        if (_contact.text.trim().isEmpty ||
            !RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$').hasMatch(email)) {
          return l10n.vendorFillAll;
        }
        if (_password.text.length < 8) {
          return _t('Password must be at least 8 characters.',
              'يجب أن تتكون كلمة المرور من 8 أحرف على الأقل.');
        }
        final taken = findStaffAccount(
              email: email,
              experts: ref.read(expertsProvider),
              couriers: ref.read(couriersProvider),
              companies: ref.read(companiesProvider),
            ) !=
            null;
        if (taken) return l10n.vendorEmailTaken;
      case 2:
        if (_pin == null) {
          return _t('Put your shop on the map: tap where it is.',
              'حدّدوا موقع متجركم على الخريطة بالضغط على مكانه.');
        }
    }
    return null;
  }

  void _next() {
    final problem = _stepProblem(_step);
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    setState(() {
      _error = null;
      _step++;
    });
  }

  void _back() => setState(() {
        _error = null;
        _step--;
      });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    const features = [
      (
        Icons.storefront_outlined,
        'A shop seen by thousands of growers',
        'متجر لمنتجاتكم أمام آلاف المزارعين',
      ),
      (
        Icons.map_outlined,
        'Your place on the companies map',
        'موقعكم على خريطة الشركات',
      ),
      (
        Icons.dashboard_customize_outlined,
        'A dashboard for orders and offers',
        'لوحة لإدارة الطلبات والعروض',
      ),
    ];
    AuthBrandPanel panel({bool compact = false}) => AuthBrandPanel(
          compact: compact,
          photo: 'assets/images/ad_offers.jpg',
          titleEn: 'Sell on SmartPlanet',
          titleAr: 'بيعوا على سمارت بلانت',
          lineEn: 'Join the Palestinian companies and nurseries on the app.',
          lineAr: 'انضمّوا إلى الشركات والمشاتل الفلسطينية على التطبيق.',
          features: features,
        );

    final steps = [
      (Icons.storefront_outlined, _t('Company', 'الشركة')),
      (Icons.badge_outlined, _t('Account', 'الحساب')),
      (Icons.pin_drop_outlined, _t('Location', 'الموقع')),
    ];
    final last = _step == steps.length - 1;

    return AuthPage(
      panel: panel(),
      compactPanel: panel(compact: true),
      children: [
        AuthHeader(
          icon: Icons.storefront_rounded,
          title: _t('Register your company', 'سجّل شركتك'),
          subtitle: _t('Three short steps, then we review your request.',
              'ثلاث خطوات قصيرة، ثم نراجع طلبكم.'),
        ),
        _StepBar(steps: steps, current: _step),
        const SizedBox(height: 18),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 320),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, a) => FadeTransition(
            opacity: a,
            child: SlideTransition(
              position: Tween(begin: const Offset(0.06, 0), end: Offset.zero)
                  .animate(a),
              child: child,
            ),
          ),
          layoutBuilder: (current, previous) => Stack(
            alignment: Alignment.topCenter,
            children: [...previous, if (current != null) current],
          ),
          child: KeyedSubtree(
            key: ValueKey(_step),
            child: switch (_step) {
              0 => _companyStep(l10n, ar),
              1 => _accountStep(l10n),
              _ => _locationStep(),
            },
          ),
        ),
        AuthError(text: _error),
        Row(
          children: [
            if (_step > 0) ...[
              SizedBox(
                height: 52,
                child: OutlinedButton(
                  key: const Key('vendor-step-back'),
                  onPressed: _sending ? null : _back,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: SpPal.ink,
                    side: const BorderSide(color: Color(0xFFDCD3C1)),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                  ),
                  child: Text(_t('Back', 'رجوع'),
                      style: SpTypography.labelLg
                          .copyWith(fontWeight: FontWeight.w800)),
                ),
              ),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: AuthPrimaryButton(
                key: Key(last ? 'vendor-register-submit' : 'vendor-step-next'),
                label: last ? l10n.vendorSubmit : _t('Next', 'التالي'),
                submittingLabel: _t('Sending…', 'جارٍ الإرسال…'),
                successLabel: l10n.vendorSubmit,
                busy: _sending,
                success: false,
                onPressed: _sending ? () {} : (last ? _submit : _next),
              ),
            ),
          ],
        ),
        AuthSwitchLine(
          question: _t('Already registered?', 'لديكم حساب شركة؟'),
          action: _t('Sign in', 'تسجيل الدخول'),
          onTap: () => context.go(AppRoutes.signIn),
        ),
      ],
    );
  }

  Widget _companyStep(AppLocalizations l10n, bool ar) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AuthField(
            label: l10n.vendorCompanyName,
            icon: Icons.storefront_outlined,
            hint: _t('e.g. Green Valley Nursery', 'مثال: مشتل الوادي الأخضر'),
            controller: _name,
            textInputAction: TextInputAction.next,
          ),
          _CityPicker(
            value: _city,
            arabic: ar,
            label: l10n.vendorCity,
            onChanged: (c) => setState(() {
              _city = c;
              // A pin far from the new city no longer fits it.
              _pin = null;
              _camera++;
            }),
          ),
          AuthField(
            label: l10n.vendorPhone,
            icon: Icons.phone_outlined,
            hint: '059 123 4567',
            controller: _phone,
            keyboardType: TextInputType.phone,
            onSubmitted: (_) => _next(),
          ),
        ],
      );

  Widget _accountStep(AppLocalizations l10n) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AuthField(
            label: l10n.vendorContact,
            icon: Icons.person_outline,
            hint: _t('Full name', 'الاسم الكامل'),
            controller: _contact,
            textInputAction: TextInputAction.next,
          ),
          AuthField(
            label: l10n.vendorEmail,
            icon: Icons.mail_outline,
            hint: 'name@company.ps',
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.email],
          ),
          AuthField(
            label:
                _t('Password (8+ characters)', 'كلمة المرور (8 أحرف أو أكثر)'),
            icon: Icons.lock_outline,
            hint: '••••••••',
            controller: _password,
            obscure: _hidePassword,
            onSubmitted: (_) => _next(),
            trailing: AuthEyeButton(
              hidden: _hidePassword,
              onTap: () => setState(() => _hidePassword = !_hidePassword),
            ),
          ),
        ],
      );

  Widget _locationStep() => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _pin == null
                ? _t('Tap your shop on the map. Customers find you there.',
                    'اضغطوا على مكان متجركم في الخريطة ليجدكم الزبائن.')
                : _t('Pinned. Tap somewhere else to move it.',
                    'تم تحديد الموقع. اضغطوا على مكان آخر لتغييره.'),
            style: SpTypography.bodyMd.copyWith(
              color: _pin == null ? SpPal.muted : SpPal.green,
              fontWeight: _pin == null ? FontWeight.w500 : FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: _pin == null ? const Color(0xFFDCD3C1) : SpPal.green,
                width: _pin == null ? 1 : 1.6,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: DeliveryMap(
                key: ValueKey('vendor-pin-map-$_camera'),
                height: 240,
                showWarehouse: false,
                center: _pin ?? centerFor(_city ?? 'Nablus'),
                zoom: _pin == null ? 13 : 16,
                pins: [
                  if (_pin != null) MapPin(point: _pin!, kind: MapPinKind.shop),
                ],
                onTap: (p) => setState(() {
                  _pin = p;
                  _error = null;
                  _city ??= nearestCity(p);
                }),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              OutlinedButton.icon(
                key: const Key('vendor-use-location'),
                onPressed: _locating ? null : _useMyLocation,
                icon: _locating
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.my_location, size: 18),
                label: Text(_t('Use my location', 'استخدم موقعي الحالي')),
                style: OutlinedButton.styleFrom(
                  foregroundColor: SpPal.green,
                  side: const BorderSide(color: SpPal.green),
                  shape: const StadiumBorder(),
                ),
              ),
              if (_pin != null)
                TextButton.icon(
                  onPressed: () => setState(() => _pin = null),
                  icon: const Icon(Icons.close, size: 16),
                  label: Text(_t('Remove pin', 'إزالة العلامة')),
                  style: TextButton.styleFrom(foregroundColor: SpPal.red),
                ),
            ],
          ),
          if (_locateError != null) ...[
            const SizedBox(height: 6),
            Text(
              _locateError!,
              style: SpTypography.labelMd.copyWith(color: SpPal.red),
            ),
          ],
          const SizedBox(height: 4),
        ],
      );
}

/// Company → account → location: done steps get a tick, and the bar under
/// them fills as the company moves on.
class _StepBar extends StatelessWidget {
  const _StepBar({required this.steps, required this.current});

  final List<(IconData, String)> steps;
  final int current;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final (i, (icon, label)) in steps.indexed) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(end: i <= current ? 1 : 0),
                  duration: const Duration(milliseconds: 400),
                  curve: Curves.easeOutCubic,
                  builder: (context, v, _) => ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: v,
                      minHeight: 5,
                      backgroundColor: const Color(0xFFE7DFCE),
                      valueColor: const AlwaysStoppedAnimation(SpPal.green),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      i < current ? Icons.check_circle_rounded : icon,
                      size: 17,
                      color: i <= current ? SpPal.green : SpPal.muted,
                    ),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        label,
                        overflow: TextOverflow.ellipsis,
                        style: SpTypography.labelMd.copyWith(
                          color: i <= current ? SpPal.ink : SpPal.muted,
                          fontWeight:
                              i == current ? FontWeight.w900 : FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// The city, chosen from the cities we serve, drawn like the other fields.
class _CityPicker extends StatelessWidget {
  const _CityPicker({
    required this.value,
    required this.arabic,
    required this.label,
    required this.onChanged,
  });

  final String? value;
  final bool arabic;
  final String label;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    const none = OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(14)),
      borderSide: BorderSide.none,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: SpTypography.labelMd.copyWith(
              color: SpPal.ink,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFDCD3C1)),
              boxShadow: const [
                BoxShadow(
                    color: Color(0x08000000),
                    blurRadius: 6,
                    offset: Offset(0, 2)),
              ],
            ),
            child: DropdownButtonFormField<String>(
              key: ValueKey('vendor-city-${value ?? ''}'),
              initialValue: value,
              isExpanded: true,
              hint: Text(
                arabic ? 'اختر المدينة' : 'Choose the city',
                style: SpTypography.bodyMd
                    .copyWith(color: SpPal.muted.withValues(alpha: 0.65)),
              ),
              style: SpTypography.bodyLg.copyWith(color: SpPal.ink),
              dropdownColor: Colors.white,
              borderRadius: BorderRadius.circular(14),
              icon: const Icon(Icons.keyboard_arrow_down_rounded,
                  color: SpPal.muted),
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.location_city_outlined,
                    size: 20, color: SpPal.muted),
                filled: false,
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                border: none,
                enabledBorder: none,
                focusedBorder: none,
              ),
              items: [
                for (final (en, ar) in kCities)
                  DropdownMenuItem(value: en, child: Text(arabic ? ar : en)),
              ],
              onChanged: (c) {
                if (c != null) onChanged(c);
              },
            ),
          ),
        ],
      ),
    );
  }
}
