import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/ai/ai_client.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/sp_sub_page.dart';
import '../../core/widgets/sp_tatreez.dart';
import '../../l10n/generated/app_localizations.dart';
import '../store/application/store_controller.dart';
import 'application/vendors_controller.dart';
import '../store/application/product_errors.dart';
import '../../core/models/plant_care.dart';
import '../store/presentation/widgets/product_traits.dart';

/// Company adds a product: photo, name, price, stock and a description
/// that can be drafted from the product name.
Future<void> showVendorProductForm(
  BuildContext context,
  WidgetRef ref,
  Company company,
) async {
  final saved = await showDialog<bool>(
    context: context,
    builder: (_) => _VendorProductDialog(company: company),
  );
  if (saved == true && context.mounted) {
    spSnack(context, AppLocalizations.of(context)!.vendorAdded);
  }
}

class _VendorProductDialog extends ConsumerStatefulWidget {
  const _VendorProductDialog({required this.company});

  final Company company;

  @override
  ConsumerState<_VendorProductDialog> createState() =>
      _VendorProductDialogState();
}

class _VendorProductDialogState extends ConsumerState<_VendorProductDialog> {
  Set<StoreCategory> _categories = {StoreCategory.indoor};
  Set<PlantProblem> _treats = {};
  ProductCare _care = const ProductCare(
    light: PlantLight.indirect,
    waterEveryDays: 7,
    difficulty: PlantDifficulty.easy,
    petSafe: false,
  );

  final _name = TextEditingController();
  final _price = TextEditingController();
  final _stock = TextEditingController(text: '10');
  final _descAr = TextEditingController();
  final _descEn = TextEditingController();
  Uint8List? _photo;
  bool _drafting = false;

  @override
  void dispose() {
    for (final c in [_name, _price, _stock, _descAr, _descEn]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 1400,
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();
    setState(() => _photo = bytes);
  }

  /// Asks the assistant for a short description in both languages.
  Future<void> _draftDescription() async {
    final l10n = AppLocalizations.of(context)!;
    final name = _name.text.trim();
    if (name.isEmpty) {
      spSnack(context, l10n.vendorNameFirst);
      return;
    }
    setState(() => _drafting = true);
    try {
      final reply = await askAi(
        'Write a short product description for a plant and garden shop in '
        'Palestine. Product: "$name". Seller: ${widget.company.name}. '
        'Plain, factual, two sentences, no emoji, no exclamation marks, no '
        'markdown. Reply with exactly two lines: the first line in Arabic, '
        'the second line starting with "EN:" in English.',
      );
      final lines = reply
          .split('\n')
          .map((l) => l.trim())
          .where((l) => l.isNotEmpty)
          .toList();
      final en = lines.firstWhere(
        (l) => l.toUpperCase().startsWith('EN:'),
        orElse: () => '',
      );
      final ar = lines.where((l) => l != en).join(' ');
      if (!mounted) return;
      setState(() {
        _descAr.text = ar.replaceAll('*', '');
        _descEn.text =
            en.replaceFirst(RegExp(r'^EN:\s*', caseSensitive: false), '');
      });
    } catch (_) {
      if (mounted) spSnack(context, l10n.aiServerDown);
    } finally {
      if (mounted) setState(() => _drafting = false);
    }
  }

  bool _saving = false;

  Future<void> _save() async {
    if (_saving) return;
    final l10n = AppLocalizations.of(context)!;
    final price = double.tryParse(_price.text.trim());
    final stock = int.tryParse(_stock.text.trim());
    if (_name.text.trim().isEmpty || price == null || stock == null) {
      spSnack(context, l10n.adminInvalidProduct);
      return;
    }
    setState(() => _saving = true);
    final error = await ref.read(storeControllerProvider.notifier).addProduct(
          name: _name.text.trim(),
          nursery: widget.company.name,
          price: price,
          stock: stock,
          descriptionEn: _descEn.text.trim(),
          descriptionAr: _descAr.text.trim(),
          approved: false,
          photo: _photo,
          categories: _categories,
          care: _care,
          treats: _treats,
        );
    if (!mounted) return;
    setState(() => _saving = false);
    if (error != null) {
      spSnack(context, productErrorText(context, error));
      return;
    }
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 540),
        child: SpEmbroideredPanel(
          padding: const EdgeInsets.all(18),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.adminAddProduct,
                  style: SpTypography.titleMd.copyWith(
                    color: SpPal.ink,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 14),
                // Photo
                InkWell(
                  key: const Key('vendor-photo'),
                  onTap: _pickPhoto,
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    height: 150,
                    decoration: BoxDecoration(
                      color: SpPal.stone,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: kSpLine),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: _photo != null
                        ? Image.memory(_photo!, fit: BoxFit.cover)
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.add_a_photo_outlined,
                                color: SpPal.green,
                                size: 32,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                l10n.vendorAddPhoto,
                                style: SpTypography.labelLg.copyWith(
                                  color: SpPal.ink,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
                const SizedBox(height: 12),
                SpInkField(
                  controller: _name,
                  label: l10n.adminProductName,
                  icon: Icons.local_florist_outlined,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: SpInkField(
                        controller: _price,
                        label: l10n.adminProductPrice,
                        icon: Icons.sell_outlined,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SpInkField(
                        controller: _stock,
                        label: l10n.adminProductStock,
                        icon: Icons.inventory_2_outlined,
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.vendorDescription,
                        style: SpTypography.labelMd.copyWith(
                          color: SpPal.ink,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    TextButton.icon(
                      key: const Key('vendor-draft'),
                      onPressed: _drafting ? null : _draftDescription,
                      icon: _drafting
                          ? const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: SpPal.green,
                              ),
                            )
                          : const Icon(
                              Icons.edit_note,
                              color: SpPal.green,
                              size: 20,
                            ),
                      label: Text(
                        l10n.vendorDraft,
                        style: SpTypography.labelLg.copyWith(
                          color: SpPal.green,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                SpInkField(
                  controller: _descAr,
                  label: l10n.adminProductDescAr,
                  maxLines: 3,
                ),
                const SizedBox(height: 10),
                SpInkField(
                  controller: _descEn,
                  label: l10n.adminProductDescEn,
                  maxLines: 3,
                ),
                ProductTraitsFields(
                  categories: _categories,
                  care: _care,
                  onCategories: (v) => setState(() => _categories = v),
                  onCare: (v) => setState(() => _care = v),
                  treats: _treats,
                  onTreats: (v) => setState(() => _treats = v),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: SpInkButton(
                        label: l10n.cancel,
                        color: SpPal.card,
                        textColor: SpPal.ink,
                        expand: true,
                        onPressed: () => Navigator.pop(context, false),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: SpInkButton(
                        key: const Key('vendor-product-save'),
                        label: l10n.adminSave,
                        expand: true,
                        onPressed: _save,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
