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
import '../../l10n/generated/app_localizations.dart';
import 'application/experts_controller.dart';
import 'expert_page.dart';
import 'experts_screen.dart';

bool _ar(BuildContext c) => Localizations.localeOf(c).languageCode == 'ar';
String _t(BuildContext c, String en, String ar) => _ar(c) ? ar : en;

/// The engineer edits their public page: photo, name, specialty, city,
/// years of experience, bio and services (PATCH /experts/me).
class ExpertProfileForm extends ConsumerStatefulWidget {
  const ExpertProfileForm({super.key, required this.expert});

  final Expert expert;

  @override
  ConsumerState<ExpertProfileForm> createState() => _ExpertProfileFormState();
}

class _ExpertProfileFormState extends ConsumerState<ExpertProfileForm> {
  late final _name = TextEditingController();
  late final _city = TextEditingController();
  late final _years = TextEditingController();
  late final _bio = TextEditingController();
  late final _services = TextEditingController();
  late ExpertSpecialty _specialty = widget.expert.specialty;
  String? _photo;
  bool _photoChanged = false;
  bool _saving = false;
  bool _filled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_filled) return;
    _filled = true;
    final e = widget.expert;
    _name.text = e.name.of(context);
    _city.text = e.city.of(context);
    _years.text = '${e.yearsExperience}';
    _bio.text = e.bio.of(context);
    _services.text = e.services.map((s) => s.of(context)).join('\n');
    _photo = e.photo;
  }

  @override
  void dispose() {
    for (final c in [_name, _city, _years, _bio, _services]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final token = ref.read(sessionProvider).token;
    final x = await ImagePicker()
        .pickImage(source: ImageSource.gallery, maxWidth: 800);
    if (x == null || token == null) return;
    try {
      final url = await apiUploadPhoto(token, await x.readAsBytes());
      if (mounted) {
        setState(() {
          _photo = url;
          _photoChanged = true;
        });
      }
    } on ApiException {
      if (mounted) {
        spSnack(
            context, _t(context, 'Photo not uploaded.', 'تعذّر رفع الصورة.'));
      }
    }
  }

  Future<void> _save() async {
    final years = int.tryParse(_years.text.trim());
    if (years == null) {
      spSnack(context,
          _t(context, 'Write the years as a number.', 'أدخل سنوات الخبرة رقماً.'));
      return;
    }
    setState(() => _saving = true);
    final error = await ref.read(expertsProvider.notifier).saveMyProfile(
          name: _name.text.trim(),
          specialty: _specialty,
          city: _city.text.trim(),
          yearsExperience: years,
          bio: _bio.text.trim(),
          services: [
            for (final l in _services.text.split('\n'))
              if (l.trim().isNotEmpty) l.trim(),
          ],
          photoUrl: _photo,
          photoChanged: _photoChanged,
        );
    if (!mounted) return;
    setState(() => _saving = false);
    if (error == null) _photoChanged = false;
    spSnack(
      context,
      switch (error) {
        null => _t(context, 'Saved.', 'تم الحفظ.'),
        'need_name' => _t(context, 'Write your name.', 'أدخل اسمك.'),
        'need_city' => _t(context, 'Write your city.', 'أدخل مدينتك.'),
        'bad_years' => _t(context, 'Check the years.', 'تحقق من سنوات الخبرة.'),
        _ => _t(context, 'Not saved.', 'تعذّر الحفظ.'),
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final e = widget.expert;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                _t(context, 'This is what customers see on your page.',
                    'هكذا يراك العملاء في صفحتك.'),
                style: SpTypography.bodyMd.copyWith(color: SpPal.muted),
              ),
            ),
            TextButton.icon(
              key: const Key('expert-view-page'),
              onPressed: () => context.push(AppRoutes.expert(e.id)),
              icon: const Icon(Icons.open_in_new, size: 18),
              label: Text(_t(context, 'View my page', 'عرض صفحتي')),
              style: TextButton.styleFrom(foregroundColor: SpPal.green),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            InkWell(
              key: const Key('expert-photo'),
              onTap: _pickPhoto,
              customBorder: const CircleBorder(),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  if (_photo != null)
                    Container(
                      width: 88,
                      height: 88,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: kSpLine),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: spImage(_photo!, fit: BoxFit.cover),
                    )
                  else
                    ExpertAvatar(expert: e, size: 88),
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _t(context, 'Tap the photo to change it.',
                        'اضغط على الصورة لتغييرها.'),
                    style: SpTypography.labelMd.copyWith(color: SpPal.muted),
                  ),
                  if (_photo != null)
                    TextButton(
                      onPressed: () => setState(() {
                        _photo = null;
                        _photoChanged = true;
                      }),
                      style: TextButton.styleFrom(
                        foregroundColor: SpPal.red,
                        padding: EdgeInsets.zero,
                      ),
                      child: Text(_t(context, 'Remove photo', 'إزالة الصورة')),
                    ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        SpInkField(
          controller: _name,
          label: _t(context, 'Name', 'الاسم'),
          icon: Icons.person_outline,
        ),
        const SizedBox(height: 12),
        Text(
          _t(context, 'Specialty', 'التخصص'),
          style: SpTypography.labelMd.copyWith(
            color: SpPal.ink,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final s in ExpertSpecialty.values)
              ChoiceChip(
                key: Key('specialty-${s.name}'),
                selected: _specialty == s,
                onSelected: (_) => setState(() => _specialty = s),
                avatar: Icon(s.icon,
                    size: 16,
                    color: _specialty == s ? Colors.white : SpPal.green),
                label: Text(specialtyLabel(l10n, s)),
                labelStyle: SpTypography.labelMd.copyWith(
                  color: _specialty == s ? Colors.white : SpPal.ink,
                  fontWeight: FontWeight.w700,
                ),
                selectedColor: SpPal.green,
                backgroundColor: SpPal.card,
                showCheckmark: false,
                side:
                    BorderSide(color: _specialty == s ? SpPal.green : kSpLine),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              flex: 3,
              child: SpInkField(
                controller: _city,
                label: _t(context, 'City', 'المدينة'),
                icon: Icons.location_on_outlined,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: SpInkField(
                controller: _years,
                label: _t(context, 'Years of experience', 'سنوات الخبرة'),
                icon: Icons.workspace_premium_outlined,
                keyboardType: TextInputType.number,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SpInkField(
          controller: _bio,
          label: _t(context, 'About you', 'نبذة عنك'),
          hint: _t(context, 'Your study, experience, what you help with...',
              'دراستك، خبرتك، المجالات التي تساعد فيها...'),
          icon: Icons.info_outline,
          maxLines: 4,
          keyboardType: TextInputType.multiline,
        ),
        const SizedBox(height: 10),
        SpInkField(
          controller: _services,
          label:
              _t(context, 'Services (one per line)', 'الخدمات (كل خدمة في سطر)'),
          hint: _t(context, 'Plant disease diagnosis\nIrrigation advice',
              'تشخيص أمراض النبات\nنصائح الري'),
          icon: Icons.checklist,
          maxLines: 5,
          keyboardType: TextInputType.multiline,
        ),
        const SizedBox(height: 16),
        SpInkButton(
          key: const Key('expert-profile-save'),
          label: _saving
              ? _t(context, 'Saving…', 'جارٍ الحفظ…')
              : _t(context, 'Save', 'حفظ'),
          icon: Icons.check,
          expand: true,
          onPressed: _saving ? null : _save,
        ),
      ],
    );
  }
}
