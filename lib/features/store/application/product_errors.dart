import 'package:flutter/widgets.dart';

/// Error codes from the product routes, in the current language.
String productErrorText(BuildContext context, String code) {
  final ar = Localizations.localeOf(context).languageCode == 'ar';
  final (en, arText) = switch (code) {
    'in_orders' => (
        'This product is in past orders, so it can\'t be deleted. Set its stock to 0 instead.',
        'لا يمكن حذف المنتج لوجوده في طلبات سابقة. اجعل المخزون 0 بدلاً من ذلك.'
      ),
    'forbidden' => (
        'You don\'t have permission to do this.',
        'ليست لديك صلاحية لتنفيذ هذا الإجراء.'
      ),
    'no_token' || 'bad_token' => (
        'Sign in again to save changes.',
        'يرجى تسجيل الدخول مجدداً لحفظ التعديل.'
      ),
    'bad_name' => ('Enter a product name.', 'أدخل اسم المنتج.'),
    'bad_price' => ('Enter a valid price.', 'أدخل سعراً صحيحاً.'),
    'bad_stock' => ('Enter a valid stock number.', 'أدخل كمية مخزون صحيحة.'),
    'bad_company' => ('Enter the company name.', 'أدخل اسم الشركة.'),
    'too_big' => (
        'The photo must be under 5 MB.',
        'يجب ألا يتجاوز حجم الصورة 5 ميغابايت.'
      ),
    'bad_image' => (
        'Use a JPG, PNG or WEBP photo.',
        'استخدم صورة بصيغة JPG أو PNG أو WEBP.'
      ),
    'network' => (
        'Could not reach the server. Nothing was saved.',
        'تعذّر الاتصال بالخادم. لم يتم حفظ أي تغيير.'
      ),
    _ => ('Could not save. Try again.', 'تعذّر الحفظ. يرجى المحاولة مرة أخرى.'),
  };
  return ar ? arText : en;
}
