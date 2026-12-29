import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/geo/places.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/sp_sub_page.dart';
import '../../core/widgets/sp_tatreez.dart';
import '../../l10n/generated/app_localizations.dart';
import 'application/account_controllers.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  late final TextEditingController _name;
  late final TextEditingController _email;
  late final TextEditingController _phone;
  late final TextEditingController _city;

  @override
  void initState() {
    super.initState();
    final p = ref.read(profileProvider);
    _name = TextEditingController(text: p.name);
    _email = TextEditingController(text: p.email);
    _phone = TextEditingController(text: p.phone);
    _city = TextEditingController(text: p.city);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _city.text = cityIn(context, _city.text);
  }

  @override
  void dispose() {
    for (final c in [_name, _email, _phone, _city]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    if (_name.text.trim().isEmpty) {
      spSnack(context, l10n.editProfileNameRequired);
      return;
    }
    final error = await ref.read(profileProvider.notifier).update(
          UserProfile(
            name: _name.text.trim(),
            email: _email.text.trim(),
            phone: _phone.text.trim(),
            city: cityName(_city.text.trim(), arabic: false),
          ),
        );
    if (!mounted) return;
    if (error != null) {
      final ar = Localizations.localeOf(context).languageCode == 'ar';
      spSnack(
          context,
          error == 'network'
              ? (ar
                  ? 'تعذّر الاتصال بالخادم. لم يتم حفظ أي تغيير.'
                  : 'Could not reach the server.')
              : (ar
                  ? 'تعذّر الحفظ. تحقق من الاسم.'
                  : 'Not saved. Check the name.'));
      return;
    }
    spSnack(context, l10n.editProfileSaved);
    spPopOrHome(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final profile = ref.watch(profileProvider);

    return SpSubPage(
      eyebrow: l10n.profileEyebrow,
      title: l10n.editProfileTitle,
      maxWidth: 560,
      bottomBar: SpInkButton(
        key: const Key('edit-profile-save'),
        label: l10n.editProfileSave,
        icon: Icons.check,
        expand: true,
        onPressed: _save,
      ),
      children: [
        Center(
          child: SpAvatarArch(initials: profile.initials, size: 96),
        ),
        const SizedBox(height: 20),
        SpInkField(
          controller: _name,
          label: l10n.editProfileName,
          icon: Icons.person_outline,
        ),
        const SizedBox(height: 14),
        SpInkField(
          controller: _email,
          label: l10n.editProfileEmail,
          icon: Icons.mail_outline,
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 14),
        SpInkField(
          controller: _phone,
          label: l10n.editProfilePhone,
          icon: Icons.phone_outlined,
          keyboardType: TextInputType.phone,
        ),
        const SizedBox(height: 14),
        SpInkField(
          controller: _city,
          label: l10n.editProfileCity,
          icon: Icons.location_city_outlined,
        ),
      ],
    );
  }
}

/// The user's initials inside an arched stone window.
class SpAvatarArch extends StatelessWidget {
  const SpAvatarArch({super.key, required this.initials, this.size = 96});

  final String initials;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Color(0xFFDCE7D9),
      ),
      child: Text(
        initials,
        style: SpTypography.titleMd.copyWith(
          color: SpPal.green,
          fontWeight: FontWeight.w700,
          fontSize: size * 0.34,
          height: 1,
        ),
      ),
    );
  }
}
