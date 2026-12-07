part of 'my_garden_screen.dart';

/// What the "add plant" window gives back.
class _NewPlant {
  const _NewPlant({
    required this.name,
    required this.type,
    this.waterEveryDays,
    this.light = PlantLight.unknown,
    this.photo,
    this.note,
  });

  final String name;
  final String type;
  final int? waterEveryDays;
  final PlantLight light;

  /// The uploaded photo ('/uploads/...').
  final String? photo;

  /// Care tips from the photo check.
  final String? note;
}

/// "Add plant": take or pick a photo and the AI fills in the name, the kind,
/// how often to water and the light it needs (POST /garden/identify). All of
/// it can still be changed by hand, or typed without a photo.
class _AddPlantDialog extends ConsumerStatefulWidget {
  const _AddPlantDialog();

  @override
  ConsumerState<_AddPlantDialog> createState() => _AddPlantDialogState();
}

class _AddPlantDialogState extends ConsumerState<_AddPlantDialog> {
  final _name = TextEditingController();
  final _type = TextEditingController();
  final _every = TextEditingController(text: '7');
  PlantLight _light = PlantLight.unknown;
  Uint8List? _bytes;
  String? _photo;
  List<String> _tips = const [];
  String? _scientific;
  double? _sure;
  bool _checking = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _type.dispose();
    _every.dispose();
    super.dispose();
  }

  bool get _ar => Localizations.localeOf(context).languageCode == 'ar';
  String _t(String en, String ar) => _ar ? ar : en;

  Future<void> _pick(ImageSource source) async {
    final x = await ImagePicker()
        .pickImage(source: source, maxWidth: 1400, imageQuality: 85);
    if (x == null) return;
    final bytes = await x.readAsBytes();
    final token = ref.read(sessionProvider).token;
    setState(() {
      _bytes = bytes;
      _checking = true;
      _error = null;
    });
    if (token == null) {
      setState(() {
        _checking = false;
        _error = _t('Sign in to recognise the plant.',
            'سجّل الدخول للتعرف على النبتة.');
      });
      return;
    }
    try {
      // The photo is kept for the plant's card; the check runs at the same
      // time.
      final upload = apiUploadPhoto(token, bytes);
      final req =
          http.MultipartRequest('POST', Uri.parse('$kApiBase/garden/identify'))
            ..headers['Authorization'] = 'Bearer $token'
            ..files.add(http.MultipartFile.fromBytes('image', bytes,
                filename: 'plant.jpg',
                contentType: MediaType('image', 'jpeg')));
      final res = await http.Response.fromStream(
          await req.send().timeout(const Duration(seconds: 60)));
      _photo = await upload;
      if (!mounted) return;
      if (res.statusCode != 200) throw Exception('HTTP ${res.statusCode}');
      final j = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
      if (j['isPlant'] != true) {
        setState(() {
          _checking = false;
          _error = _t("That doesn't look like a plant. Try another photo.",
              'لا يبدو أن الصورة لنبتة. جرّب صورة أوضح.');
        });
        return;
      }
      setState(() {
        _checking = false;
        _name.text = j['name'] as String? ?? '';
        _type.text = j['type'] as String? ?? '';
        final every = (j['waterEveryDays'] as num?)?.toInt();
        if (every != null) _every.text = '$every';
        _light =
            PlantLight.values.where((l) => l.name == j['light']).firstOrNull ??
                PlantLight.unknown;
        _tips = [
          for (final t in (j['tips'] as List? ?? const []))
            if (t is String) t,
        ];
        _scientific = j['scientific'] as String?;
        _sure = (j['probability'] as num?)?.toDouble();
      });
    } catch (e) {
      debugPrint('Identify failed: $e');
      if (mounted) {
        setState(() {
          _checking = false;
          _error = _t("Couldn't recognise it now. Type the name yourself.",
              'تعذّر التعرف عليها حالياً. أدخل اسمها يدوياً.');
        });
      }
    }
  }

  void _save() {
    if (_name.text.trim().isEmpty) return;
    Navigator.pop(
      context,
      _NewPlant(
        name: _name.text.trim(),
        type: _type.text.trim(),
        waterEveryDays: int.tryParse(_every.text.trim()),
        light: _light,
        photo: _photo,
        note: _tips.isEmpty
            ? null
            : '${_t('Care tips', 'نصائح العناية')}:\n'
                '${_tips.map((t) => '• $t').join('\n')}',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return _InkDialog(
      icon: Icons.add,
      title: l10n.gardenAddDialogTitle,
      cancelLabel: l10n.cancel,
      confirmLabel: l10n.gardenAddPlant,
      onConfirm: _checking ? () {} : _save,
      body: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.6,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // The photo, or the two ways to add one.
              if (_bytes != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Stack(
                    children: [
                      Image.memory(_bytes!,
                          height: 170,
                          width: double.infinity,
                          fit: BoxFit.cover),
                      if (_checking)
                        Positioned.fill(
                          child: ColoredBox(
                            color: Colors.black45,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const CircularProgressIndicator(
                                    color: Colors.white),
                                const SizedBox(height: 10),
                                Text(
                                  _t('Recognising the plant…',
                                      'جارٍ التعرف على النبتة…'),
                                  style: SpTypography.labelLg.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: SpPal.green.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(14),
                    border:
                        Border.all(color: SpPal.green.withValues(alpha: 0.3)),
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.auto_awesome,
                          color: SpPal.green, size: 26),
                      const SizedBox(height: 6),
                      Text(
                        _t('Add a photo and we fill in the rest',
                            'صوّرها وسنتعرف على اسمها واحتياجاتها'),
                        textAlign: TextAlign.center,
                        style: SpTypography.labelLg.copyWith(
                          color: SpPal.ink,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: [
                          SpInkButton(
                            key: const Key('garden-photo-camera'),
                            label: _t('Take a photo', 'صوّر'),
                            icon: Icons.photo_camera_outlined,
                            onPressed: () => _pick(ImageSource.camera),
                          ),
                          SpInkButton(
                            key: const Key('garden-photo-gallery'),
                            label: _t('From gallery', 'من الصور'),
                            icon: Icons.photo_library_outlined,
                            color: SpPal.card,
                            textColor: SpPal.green,
                            onPressed: () => _pick(ImageSource.gallery),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(
                  _error!,
                  style: SpTypography.labelMd.copyWith(color: SpPal.red),
                ),
              ],
              if (_scientific != null && !_checking) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.check_circle,
                        size: 16, color: SpPal.green),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '${_t('Recognised', 'عرفناها')}: $_scientific'
                        '${_sure == null ? '' : ' · ${(_sure! * 100).round()}%'}',
                        style: SpTypography.labelMd.copyWith(
                          color: SpPal.green,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => _pick(ImageSource.gallery),
                      child: Text(_t('Other photo', 'صورة أخرى')),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 14),
              _InkField(
                controller: _name,
                label: l10n.gardenPlantName,
                hint: l10n.gardenPlantNameHint,
                icon: Icons.spa_outlined,
              ),
              const SizedBox(height: 12),
              _InkField(
                controller: _type,
                label: l10n.gardenPlantType,
                hint: l10n.gardenPlantTypeHint,
                icon: Icons.eco_outlined,
              ),
              const SizedBox(height: 12),
              _InkField(
                controller: _every,
                label: l10n.gardenWaterEvery,
                hint: '7',
                icon: Icons.water_drop_outlined,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              Text(
                _t('Light', 'الضوء'),
                style: SpTypography.labelMd.copyWith(
                  color: SpPal.ink,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final l in PlantLight.values)
                    if (l != PlantLight.unknown)
                      ChoiceChip(
                        selected: _light == l,
                        onSelected: (_) => setState(() => _light = l),
                        label: Text(l.label(context)),
                        labelStyle: SpTypography.labelMd.copyWith(
                          color: _light == l ? Colors.white : SpPal.ink,
                          fontWeight: FontWeight.w700,
                        ),
                        selectedColor: SpPal.green,
                        backgroundColor: SpPal.card,
                        showCheckmark: false,
                        side: BorderSide(
                            color: _light == l ? SpPal.green : kSpLine),
                      ),
                ],
              ),
              if (_tips.isNotEmpty) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: SpPal.stone.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _t('Care tips', 'نصائح العناية'),
                        style: SpTypography.labelLg.copyWith(
                          color: SpPal.ink,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      for (final t in _tips)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            '• $t',
                            style: SpTypography.bodyMd
                                .copyWith(color: SpPal.ink, height: 1.5),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
