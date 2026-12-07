import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/session/session_provider.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/sp_popover.dart';
import '../../core/widgets/sp_sub_page.dart';
import '../../core/widgets/sp_tatreez.dart';
import '../store/application/store_controller.dart';

bool _ar(BuildContext c) => Localizations.localeOf(c).languageCode == 'ar';
String _t(BuildContext c, String en, String ar) => _ar(c) ? ar : en;

/// Opens the sizes (or weights) of [product]: each with its own price and
/// stock. With sizes, the product's price is the cheapest one and its
/// stock all of them together.
Future<void> showProductSizes(BuildContext context, StoreProduct product) =>
    showSpPopover<void>(
      context,
      title:
          _t(context, 'Sizes · ${product.name}', 'الأحجام · ${product.name}'),
      icon: Icons.straighten,
      builder: (_) => _SizesEditor(product: product),
    );

/// A small button on a product row: "Sizes (3)" or "Add sizes".
class ProductSizesButton extends StatelessWidget {
  const ProductSizesButton({super.key, required this.product});

  final StoreProduct product;

  @override
  Widget build(BuildContext context) {
    final n = product.variants.length;
    return InkWell(
      key: Key('vendor-sizes-${product.id}'),
      borderRadius: BorderRadius.circular(20),
      onTap: () => showProductSizes(context, product),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: SpPal.indigo.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.straighten, size: 14, color: SpPal.indigo),
            const SizedBox(width: 4),
            Text(
              n == 0
                  ? _t(context, 'Add sizes', 'إضافة أحجام')
                  : _t(context, 'Sizes ($n)', 'الأحجام ($n)'),
              style: SpTypography.labelSm.copyWith(
                color: SpPal.indigo,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Row {
  _Row({this.id, String label = '', String price = '', String stock = ''})
      : label = TextEditingController(text: label),
        price = TextEditingController(text: price),
        stock = TextEditingController(text: stock);

  final String? id;
  final TextEditingController label;
  final TextEditingController price;
  final TextEditingController stock;

  void dispose() {
    label.dispose();
    price.dispose();
    stock.dispose();
  }
}

class _SizesEditor extends ConsumerStatefulWidget {
  const _SizesEditor({required this.product});

  final StoreProduct product;

  @override
  ConsumerState<_SizesEditor> createState() => _SizesEditorState();
}

class _SizesEditorState extends ConsumerState<_SizesEditor> {
  late final List<_Row> _rows = [
    for (final v in widget.product.variants)
      _Row(
        id: v.id,
        label: v.label,
        price: _num(v.basePrice ?? v.price),
        stock: '${v.stock}',
      ),
  ];
  bool _saving = false;
  String? _error;

  static String _num(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(2);

  @override
  void initState() {
    super.initState();
    if (_rows.isEmpty) {
      // Start with the product as it is today, plus one more to fill in.
      final p = widget.product;
      _rows.add(_Row(price: _num(p.basePrice ?? p.price), stock: '${p.stock}'));
      _rows.add(_Row());
    }
  }

  @override
  void dispose() {
    for (final r in _rows) {
      r.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final list = <Map<String, Object?>>[];
    for (final r in _rows) {
      final label = r.label.text.trim();
      if (label.isEmpty && r.price.text.trim().isEmpty) continue;
      final price = double.tryParse(r.price.text.trim());
      final stock =
          int.tryParse(r.stock.text.trim().isEmpty ? '0' : r.stock.text.trim());
      if (label.isEmpty ||
          price == null ||
          price < 0 ||
          stock == null ||
          stock < 0) {
        setState(() => _error = _t(
            context,
            'Each size needs a name, a price and a stock.',
            'يجب أن يكون لكل حجم اسم وسعر وكمية.'));
        return;
      }
      list.add({
        if (r.id != null) 'id': r.id,
        'label': label,
        'price': price,
        'stock': stock
      });
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await apiSend('PUT', '/products/${widget.product.id}/variants',
          token: ref.read(sessionProvider).token, body: list);
      await ref.read(storeControllerProvider.notifier).load();
      if (!mounted) return;
      Navigator.of(context).pop();
      spSnack(
        context,
        list.isEmpty
            ? _t(context, 'Sizes removed.', 'تمت إزالة الأحجام.')
            : _t(context, 'Sizes saved.', 'تم حفظ الأحجام.'),
      );
    } on ApiException {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = _t(context, 'Could not save. Try again.',
            'تعذّر الحفظ، يرجى المحاولة مرة أخرى.');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    InputDecoration deco(String hint) => InputDecoration(
          hintText: hint,
          isDense: true,
          filled: true,
          fillColor: SpPal.card,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          _t(
            context,
            'Customers pick one of these on the product page. Each has its own price and stock.',
            'يختار العميل أحدها في صفحة المنتج. لكل حجم سعره وكميته.',
          ),
          style: SpTypography.bodyMd.copyWith(color: SpPal.muted),
        ),
        const SizedBox(height: 12),
        for (final (i, r) in _rows.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: TextField(
                    key: Key('size-label-$i'),
                    controller: r.label,
                    decoration:
                        deco(_t(context, 'Small, 1 kg...', 'صغير، 1 كغ...')),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  flex: 2,
                  child: TextField(
                    key: Key('size-price-$i'),
                    controller: r.price,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: deco(_t(context, 'Price ₪', 'السعر ₪')),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  flex: 2,
                  child: TextField(
                    key: Key('size-stock-$i'),
                    controller: r.stock,
                    keyboardType: TextInputType.number,
                    decoration: deco(_t(context, 'Stock', 'الكمية')),
                  ),
                ),
                IconButton(
                  tooltip: _t(context, 'Remove', 'إزالة'),
                  onPressed: () => setState(() => _rows.removeAt(i).dispose()),
                  icon: const Icon(Icons.close, color: SpPal.red, size: 20),
                ),
              ],
            ),
          ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            key: const Key('size-add'),
            onPressed: _rows.length >= 12
                ? null
                : () => setState(() => _rows.add(_Row())),
            icon: const Icon(Icons.add),
            label: Text(_t(context, 'Add a size', 'إضافة حجم')),
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 6),
          Text(_error!, style: SpTypography.labelMd.copyWith(color: SpPal.red)),
        ],
        const SizedBox(height: 10),
        SpInkButton(
          key: const Key('size-save'),
          label: _t(context, 'Save sizes', 'حفظ الأحجام'),
          icon: Icons.check,
          expand: true,
          onPressed: _saving ? null : _save,
        ),
      ],
    );
  }
}
