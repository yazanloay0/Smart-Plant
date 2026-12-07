import 'package:flutter/widgets.dart';

/// Error codes from the order routes, in the current language.
String orderErrorText(BuildContext context, String code) {
  final ar = Localizations.localeOf(context).languageCode == 'ar';
  final (en, arText) = switch (code) {
    'out_of_stock' => (
        'Some items are no longer in stock. Check your cart.',
        'نفد مخزون بعض المنتجات. يرجى مراجعة السلة.'
      ),
    'unavailable' => (
        'A product in your cart is no longer sold.',
        'أحد المنتجات في السلة لم يعد متوفراً في المتجر.'
      ),
    'bad_coupon' => ('This coupon is not valid.', 'رمز الخصم غير صالح.'),
    'coupon_min' => (
        'Your order is below the coupon\'s minimum.',
        'قيمة طلبك أقل من الحد الأدنى لرمز الخصم.'
      ),
    'empty_cart' => ('Your cart is empty.', 'سلة التسوق فارغة.'),
    'bad_address' => ('Choose a delivery address.', 'اختر عنوان التوصيل.'),
    'too_late' => (
        'This order has already moved on, so it can\'t be changed.',
        'تم شحن الطلب، ولا يمكن تعديله.'
      ),
    'forbidden' => (
        'You don\'t have permission to do this.',
        'ليست لديك صلاحية لتنفيذ هذا الإجراء.'
      ),
    'not_found' => ('Order not found.', 'الطلب غير موجود.'),
    'no_token' || 'bad_token' => (
        'Sign in again to continue.',
        'يرجى تسجيل الدخول مجدداً للمتابعة.'
      ),
    'network' => (
        'Could not reach the server. Nothing was saved.',
        'تعذّر الاتصال بالخادم. لم يتم حفظ أي تغيير.'
      ),
    _ => ('Something went wrong. Try again.', 'حدث خطأ. يرجى المحاولة مرة أخرى.'),
  };
  return ar ? arText : en;
}
