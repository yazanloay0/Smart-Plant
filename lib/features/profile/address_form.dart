import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../core/geo/device_location.dart';
import '../../core/geo/places.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/sp_sub_page.dart';
import '../../core/widgets/sp_tatreez.dart';
import '../delivery/delivery_map.dart';
import 'application/account_controllers.dart';

/// "New address" in three easy steps: what to call it (Home / Work / other),
/// the city from a list, the street, and a pin on the map so the courier
/// finds the door (tap the map, or "use my location"). Opens from My
/// addresses, checkout and visit booking. With [editing] it changes a
/// saved address instead. Returns the saved address, or null when closed.
Future<Address?> showAddressForm(
  BuildContext context,
  WidgetRef ref, {
  bool makeDefault = false,
  Address? editing,
}) {
  return showModalBottomSheet<Address>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: SpPal.paper,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => _AddressForm(makeDefault: makeDefault, editing: editing),
  );
}

enum _Kind { home, work, other }

class _AddressForm extends ConsumerStatefulWidget {
  const _AddressForm({required this.makeDefault, this.editing});

  /// Used for the order or visit right away (checkout, booking).
  final bool makeDefault;

  /// The saved address being changed, or null for a new one.
  final Address? editing;

  @override
  ConsumerState<_AddressForm> createState() => _AddressFormState();
}

class _AddressFormState extends ConsumerState<_AddressForm> {
  final _otherLabel = TextEditingController();
  final _street = TextEditingController();
  late final _phone =
      TextEditingController(text: ref.read(profileProvider).phone);
  _Kind _kind = _Kind.home;
  String _city = 'Nablus';
  LatLng? _pin;
  String? _error;

  /// Bumped when the camera should jump (city changed, location found);
  /// a plain tap only moves the pin, so the map doesn't jump under you.
  int _camera = 0;
  bool _locating = false;
  String? _locateError;

  @override
  void initState() {
    super.initState();
    final e = widget.editing;
    if (e != null) {
      const home = ['المنزل', 'البيت', 'Home'];
      const work = ['العمل', 'الشغل', 'Work'];
      _kind = home.contains(e.label)
          ? _Kind.home
          : work.contains(e.label)
              ? _Kind.work
              : _Kind.other;
      if (_kind == _Kind.other) _otherLabel.text = e.label;
      _street.text = e.street;
      _phone.text = e.phone;
      _pin = e.location;
      for (final (en, ar) in kCities) {
        if (e.city == en || e.city == ar) _city = en;
      }
      return;
    }
    // Start on the city from the profile, when it's one we know.
    final profileCity = ref.read(profileProvider).city.trim();
    for (final (en, ar) in kCities) {
      if (profileCity == en || profileCity == ar) _city = en;
    }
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
              'Your device is far from the cities we deliver to. Tap the map instead.',
              'موقع جهازك خارج المدن التي نوصل إليها. اضغط على الخريطة بدلاً من ذلك.');
        });
        return;
      }
      setState(() {
        _locating = false;
        _pin = p;
        _city = nearestCity(p);
        _camera++;
      });
    } on DeviceLocationException catch (e) {
      if (!mounted) return;
      setState(() {
        _locating = false;
        _locateError = switch (e.code) {
          'denied' => _t(
              'Location is blocked. Allow it from the lock icon next to the address bar, then try again.',
              'الوصول إلى الموقع غير مسموح. فعّله من رمز القفل بجانب عنوان الصفحة ثم حاول مرة أخرى.'),
          'unsupported' => _t('This device can\'t share its location. Tap the map instead.',
              'لا يدعم هذا الجهاز تحديد الموقع. اضغط على الخريطة بدلاً من ذلك.'),
          _ => _t('Couldn\'t find your location. Make sure location is on, or tap the map.',
              'تعذّر تحديد موقعك. تأكد من تفعيل خدمة الموقع، أو اضغط على الخريطة.'),
        };
      });
    }
  }

  @override
  void dispose() {
    _otherLabel.dispose();
    _street.dispose();
    _phone.dispose();
    super.dispose();
  }

  bool get _ar => Localizations.localeOf(context).languageCode == 'ar';
  String _t(String en, String ar) => _ar ? ar : en;

  void _save() {
    final label = switch (_kind) {
      _Kind.home => _t('Home', 'المنزل'),
      _Kind.work => _t('Work', 'العمل'),
      _Kind.other => _otherLabel.text.trim(),
    };
    final street = _street.text.trim();
    final phone = _phone.text.trim();
    if (label.isEmpty || street.isEmpty || phone.length < 7) {
      setState(() => _error = label.isEmpty
          ? _t('Give this address a name.', 'أدخل اسماً للعنوان.')
          : street.isEmpty
              ? _t('Write the street and building.', 'أدخل الشارع والمبنى.')
              : _t('Write a phone number the courier can call.',
                  'أدخل رقم هاتف يمكن لمندوب التوصيل الاتصال به.'));
      return;
    }
    final book = ref.read(addressesProvider.notifier);
    final editing = widget.editing;
    final Address address;
    if (editing != null) {
      address = Address(
        id: editing.id,
        label: label,
        city: _city,
        street: street,
        phone: phone,
        location: _pin,
      );
      book.update(address);
    } else {
      address = book.add(
        label: label,
        city: _city,
        street: street,
        phone: phone,
        location: _pin,
        makeDefault: widget.makeDefault,
      );
    }
    Navigator.pop(context, address);
  }

  @override
  Widget build(BuildContext context) {
    Widget step(String n, String title) => Padding(
          padding: const EdgeInsets.only(top: 18, bottom: 8),
          child: Row(
            children: [
              CircleAvatar(
                radius: 11,
                backgroundColor: SpPal.green,
                child: Text(
                  n,
                  style: SpTypography.labelSm.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: SpTypography.labelLg.copyWith(
                  color: SpPal.ink,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        );

    Widget kindChip(_Kind k, IconData icon, String label) => ChoiceChip(
          selected: _kind == k,
          onSelected: (_) => setState(() => _kind = k),
          showCheckmark: false,
          avatar: Icon(icon,
              size: 18, color: _kind == k ? Colors.white : SpPal.green),
          label: Text(label),
          selectedColor: SpPal.green,
          backgroundColor: SpPal.card,
          side: BorderSide(color: _kind == k ? SpPal.green : kSpLine),
          labelStyle: SpTypography.labelMd.copyWith(
            color: _kind == k ? Colors.white : SpPal.ink,
            fontWeight: FontWeight.w700,
          ),
        );

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: kSpLine,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              widget.editing != null
                  ? _t('Edit address', 'تعديل العنوان')
                  : _t('New address', 'عنوان جديد'),
              style: SpTypography.titleMd.copyWith(
                color: SpPal.ink,
                fontWeight: FontWeight.w900,
              ),
            ),
            Text(
              _t('Where should we deliver your plants?',
                  'إلى أين نوصل طلبك؟'),
              style: SpTypography.bodyMd.copyWith(color: SpPal.muted),
            ),
            step('1', _t('What is this place?', 'نوع العنوان')),
            Wrap(
              spacing: 8,
              children: [
                kindChip(_Kind.home, Icons.home_outlined, _t('Home', 'المنزل')),
                kindChip(_Kind.work, Icons.work_outline, _t('Work', 'العمل')),
                kindChip(_Kind.other, Icons.place_outlined, _t('Other', 'آخر')),
              ],
            ),
            if (_kind == _Kind.other) ...[
              const SizedBox(height: 10),
              SpInkField(
                controller: _otherLabel,
                label: _t('Name', 'الاسم'),
                hint: _t("e.g. Mum's house", 'مثال: منزل العائلة'),
                icon: Icons.bookmark_outline,
              ),
            ],
            step('2', _t('City and street', 'المدينة والشارع')),
            DropdownButtonFormField<String>(
              // Rebuilt when "use my location" picks the city.
              key: ValueKey('city-$_city'),
              initialValue: _city,
              decoration: InputDecoration(
                labelText: _t('City', 'المدينة'),
                prefixIcon: const Icon(Icons.location_city_outlined),
                filled: true,
                fillColor: SpPal.card,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: kSpLine),
                ),
              ),
              items: [
                for (final (cityEn, cityAr) in kCities)
                  DropdownMenuItem(
                    value: cityEn,
                    child: Text(_ar ? cityAr : cityEn),
                  ),
              ],
              onChanged: (v) => setState(() {
                if (v == null || v == _city) return;
                _city = v;
                _pin = null; // the map moves to the new city
                _camera++;
              }),
            ),
            const SizedBox(height: 10),
            SpInkField(
              controller: _street,
              label: _t('Street, building, floor', 'الشارع، المبنى، الطابق'),
              hint: _t('e.g. Rafidia St., Al-Amal building, 2nd floor',
                  'مثال: شارع رفيديا، عمارة الأمل، الطابق الثاني'),
              icon: Icons.signpost_outlined,
            ),
            const SizedBox(height: 10),
            SpInkField(
              controller: _phone,
              label: _t('Phone for the courier', 'هاتف للتواصل مع مندوب التوصيل'),
              icon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
            ),
            step('3', _t('Pin your door on the map', 'حدّد موقعك على الخريطة')),
            // The quick way: the device's own location.
            OutlinedButton.icon(
              key: const Key('address-my-location'),
              onPressed: _locating ? null : _useMyLocation,
              icon: _locating
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: SpPal.green),
                    )
                  : const Icon(Icons.my_location, size: 18),
              label: Text(_locating
                  ? _t('Finding you…', 'جارٍ تحديد موقعك…')
                  : _t('Use my current location', 'استخدام موقعي الحالي')),
              style: OutlinedButton.styleFrom(
                foregroundColor: SpPal.green,
                side: const BorderSide(color: SpPal.green),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                textStyle: SpTypography.labelLg
                    .copyWith(fontWeight: FontWeight.w800),
              ),
            ),
            if (_locateError != null) ...[
              const SizedBox(height: 6),
              Text(
                _locateError!,
                style: SpTypography.labelMd.copyWith(color: SpPal.red),
              ),
            ],
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(
                  _pin == null ? Icons.touch_app_outlined : Icons.check_circle,
                  size: 16,
                  color: _pin == null ? SpPal.muted : SpPal.green,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    _pin == null
                        ? _t('Or tap the map where you live (optional, but it helps the courier).',
                            'أو اضغط على موقع منزلك في الخريطة (اختياري، لكنه يساعد مندوب التوصيل).')
                        : _t('Pin set ✓ Tap the map to move it.',
                            'تم تحديد الموقع ✓ اضغط على الخريطة لتغييره.'),
                    style: SpTypography.labelMd.copyWith(
                      color: _pin == null ? SpPal.muted : SpPal.green,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (_pin != null)
                  TextButton(
                    onPressed: () => setState(() {
                      _pin = null;
                      _camera++;
                    }),
                    child: Text(_t('Clear', 'مسح'),
                        style: SpTypography.labelMd
                            .copyWith(color: SpPal.red)),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: DeliveryMap(
                // Only a city change or "my location" moves the camera;
                // a tap just moves the pin.
                key: ValueKey('$_city-$_camera'),
                height: 230,
                showWarehouse: false,
                zoom: _pin == null ? 13 : 16,
                pins: [
                  MapPin(
                    point: _pin ?? centerFor(_city),
                    kind: MapPinKind.customer,
                  ),
                ],
                onTap: (p) => setState(() => _pin = p),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.error_outline, size: 18, color: SpPal.red),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      _error!,
                      style: SpTypography.bodyMd.copyWith(color: SpPal.red),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 18),
            SpInkButton(
              key: const Key('address-save'),
              label: _t('Save address', 'حفظ العنوان'),
              icon: Icons.check,
              expand: true,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
