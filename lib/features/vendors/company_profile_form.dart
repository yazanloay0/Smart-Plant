import 'package:latlong2/latlong.dart';

import '../../core/geo/places.dart';
import '../delivery/delivery_map.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/api/api_client.dart';
import '../../core/router/app_router.dart';
import '../../core/session/session_provider.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/sp_image.dart';
import '../../core/widgets/sp_sub_page.dart';
import '../../core/widgets/sp_tatreez.dart';
import '../posts/company_page.dart';
import '../posts/companies_section.dart';
import '../store/application/store_controller.dart';

bool _ar(BuildContext c) => Localizations.localeOf(c).languageCode == 'ar';
String _t(BuildContext c, String en, String ar) => _ar(c) ? ar : en;

/// The company edits its own page: name, bio, city, address, phone, logo.
/// Saved with PATCH /companies/me (logo: PUT /companies/:id/logo).
class CompanyProfileForm extends ConsumerStatefulWidget {
  const CompanyProfileForm({super.key});

  @override
  ConsumerState<CompanyProfileForm> createState() => _CompanyProfileFormState();
}

class _CompanyProfileFormState extends ConsumerState<CompanyProfileForm> {
  final _name = TextEditingController();
  final _about = TextEditingController();
  final _city = TextEditingController();
  final _address = TextEditingController();
  final _phone = TextEditingController();

  /// The company's pin on the companies map.
  LatLng? _pin;
  String? _id;
  String? _logo;
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    for (final c in [_name, _about, _city, _address, _phone]) {
      c.dispose();
    }
    super.dispose();
  }

  String? get _token => ref.read(sessionProvider).token;

  Future<void> _load() async {
    try {
      final rows = await apiSend('GET', '/companies', token: _token) as List;
      if (rows.isNotEmpty && mounted) {
        final c = rows.first as Map<String, dynamic>;
        setState(() {
          _id = c['id'] as String;
          _logo = c['logo'] as String?;
          _name.text = c['name'] as String? ?? '';
          _about.text = c['about'] as String? ?? '';
          _city.text = c['city'] as String? ?? '';
          _address.text = c['address'] as String? ?? '';
          _phone.text = c['phone'] as String? ?? '';
          final lat = (c['lat'] as num?)?.toDouble();
          final lng = (c['lng'] as num?)?.toDouble();
          _pin = lat == null || lng == null ? null : LatLng(lat, lng);
        });
      }
    } on ApiException {
      // Shown as an empty form.
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await apiSend('PATCH', '/companies/me', token: _token, body: {
        'name': _name.text.trim(),
        'about': _about.text.trim(),
        'city': _city.text.trim(),
        'address': _address.text.trim(),
        'phone': _phone.text.trim(),
        'lat': _pin?.latitude,
        'lng': _pin?.longitude,
      });
      ref.invalidate(companiesProvider);
      if (_id != null) ref.invalidate(companyProfileProvider(_id!));
      await ref.read(storeControllerProvider.notifier).load();
      if (mounted) spSnack(context, _t(context, 'Saved.', 'تم الحفظ.'));
    } on ApiException catch (e) {
      if (mounted) {
        spSnack(
          context,
          e.code == 'name_taken'
              ? _t(context, 'Another company has this name.',
                  'توجد شركة أخرى بالاسم نفسه.')
              : _t(context, 'Not saved.', 'تعذّر الحفظ.'),
        );
      }
    }
    if (mounted) setState(() => _saving = false);
  }

  Future<void> _changeLogo() async {
    final x = await ImagePicker()
        .pickImage(source: ImageSource.gallery, maxWidth: 600);
    if (x == null || _id == null || _token == null) return;
    try {
      final url = await apiUploadPhoto(_token!, await x.readAsBytes());
      await apiSend('PUT', '/companies/$_id/logo',
          token: _token, body: {'url': url});
      if (mounted) setState(() => _logo = url);
      ref.invalidate(companyProfileProvider(_id!));
    } on ApiException {
      if (mounted) {
        spSnack(context, _t(context, 'Logo not saved.', 'تعذّر حفظ الشعار.'));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.all(30),
        child: Center(child: CircularProgressIndicator(color: SpPal.green)),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                _t(context, 'This is what customers see on your company page.',
                    'هكذا يرى العملاء صفحة شركتك.'),
                style: SpTypography.bodyMd.copyWith(color: SpPal.muted),
              ),
            ),
            if (_id != null)
              TextButton.icon(
                key: const Key('company-view-page'),
                onPressed: () => context.push(AppRoutes.company(_id!)),
                icon: const Icon(Icons.open_in_new, size: 18),
                label: Text(_t(context, 'View our page', 'عرض صفحتنا')),
                style: TextButton.styleFrom(foregroundColor: SpPal.green),
              ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            InkWell(
              key: const Key('profile-logo'),
              onTap: _changeLogo,
              customBorder: const CircleBorder(),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 84,
                    height: 84,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: kSpLine),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: _logo == null
                        ? const Icon(Icons.storefront,
                            color: SpPal.green, size: 38)
                        : spImage(_logo!, fit: BoxFit.cover),
                  ),
                  const PositionedDirectional(
                    bottom: 0,
                    end: 0,
                    child: CircleAvatar(
                      radius: 14,
                      backgroundColor: SpPal.green,
                      child: Icon(Icons.photo_camera,
                          size: 15, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                _t(context, 'Tap the logo to change it.',
                    'اضغط على الشعار لتغييره.'),
                style: SpTypography.labelMd.copyWith(color: SpPal.muted),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        LayoutBuilder(builder: (context, c) {
          final fields = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SpInkField(
                  controller: _name,
                  label: _t(context, 'Company name', 'اسم الشركة'),
                  icon: Icons.storefront_outlined),
              const SizedBox(height: 10),
              SpInkField(
                  controller: _about,
                  label: _t(context, 'About the company', 'نبذة عن الشركة'),
                  hint: _t(context, 'What you sell, since when...',
                      'ما تبيعونه، ومنذ متى...'),
                  icon: Icons.info_outline,
                  maxLines: 4),
              const SizedBox(height: 10),
              SpInkField(
                  controller: _city,
                  label: _t(context, 'City', 'المدينة'),
                  icon: Icons.location_city_outlined),
              const SizedBox(height: 10),
              SpInkField(
                  controller: _address,
                  label: _t(context, 'Address', 'العنوان'),
                  icon: Icons.location_on_outlined),
              const SizedBox(height: 10),
              SpInkField(
                  controller: _phone,
                  label: _t(context, 'Phone', 'الهاتف'),
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone),
            ],
          );
          final map = _PinPicker(
            pin: _pin,
            city: _city.text,
            onChanged: (p) => setState(() => _pin = p),
          );
          final save = SpInkButton(
            key: const Key('profile-save'),
            label: _saving
                ? _t(context, 'Saving…', 'جارٍ الحفظ…')
                : _t(context, 'Save', 'حفظ'),
            icon: Icons.check,
            expand: true,
            onPressed: _saving ? null : _save,
          );
          if (c.maxWidth >= 1100) {
            // Wide: the details on one side, the map beside them.
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: fields),
                    const SizedBox(width: 24),
                    Expanded(child: map),
                  ],
                ),
                const SizedBox(height: 16),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: SizedBox(width: 360, child: save),
                ),
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              fields,
              const SizedBox(height: 16),
              map,
              const SizedBox(height: 16),
              save,
            ],
          );
        }),
      ],
    );
  }
}

/// "Where are you?": tap the map to put the company's pin; customers find
/// it on the companies map.
class _PinPicker extends StatelessWidget {
  const _PinPicker({
    required this.pin,
    required this.city,
    required this.onChanged,
  });

  final LatLng? pin;
  final String city;
  final ValueChanged<LatLng?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Icon(Icons.pin_drop_outlined, color: SpPal.green, size: 20),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                _t(context, 'Your place on the map', 'مكانكم على الخريطة'),
                style: SpTypography.labelLg.copyWith(
                  color: SpPal.ink,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            if (pin != null)
              TextButton.icon(
                key: const Key('company-pin-clear'),
                style: TextButton.styleFrom(foregroundColor: SpPal.red),
                onPressed: () => onChanged(null),
                icon: const Icon(Icons.close, size: 16),
                label: Text(_t(context, 'Remove pin', 'إزالة العلامة')),
              ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          pin == null
              ? _t(context, 'Tap the map where your shop is, then save.',
                  'اضغطوا على موقع متجركم في الخريطة، ثم احفظوا.')
              : _t(context, 'Tap again to move it. Remember to save.',
                  'اضغطوا على موقع آخر لتغييره، ولا تنسوا الحفظ.'),
          style: SpTypography.labelMd.copyWith(color: SpPal.muted),
        ),
        const SizedBox(height: 8),
        DeliveryMap(
          key: const Key('company-pin-map'),
          height: 260,
          showWarehouse: false,
          center: centerFor(city),
          zoom: pin == null ? 13 : 15,
          pins: [
            if (pin != null) MapPin(point: pin!, kind: MapPinKind.shop),
          ],
          onTap: onChanged,
        ),
      ],
    );
  }
}
