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
    'not_ready' => (
        'The company has not packed this order yet.',
        'لم تنتهِ الشركة من تجهيز هذا الطلب بعد.'
      ),
    'past_day' => (
        'That time has already passed. Pick another one.',
        'مضى هذا الموعد. اختر موعداً آخر.'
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
    'order_unsure' => (
        'The server did not answer. Look in "My orders" before trying again.',
        'لم يصل رد من الخادم. راجع «طلباتي» قبل إعادة المحاولة.'
      ),
    'slot_taken' => (
        'That time was just booked. Pick another one.',
        'تم حجز هذا الموعد. اختر موعداً آخر.'
      ),
    'off_hours' => (
        'The engineer does not work at that time.',
        'المهندس لا يعمل في هذا الموعد.'
      ),
    'no_contact' => (
        'Talk to the engineer first, then rate them.',
        'تحدث مع المهندس أولاً ثم قيّمه.'
      ),
    'too_many' => (
        'Too many tries. Wait a little, then try again.',
        'محاولات كثيرة. انتظر قليلاً ثم حاول مرة أخرى.'
      ),
    'blocked' => ('This account is blocked.', 'تم حظر هذا الحساب.'),
    'network' || 'db_down' => (
        'Could not reach the server. Nothing was saved.',
        'تعذّر الاتصال بالخادم. لم يتم حفظ أي تغيير.'
      ),
    _ => ('Something went wrong. Try again.', 'حدث خطأ. يرجى المحاولة مرة أخرى.'),
  };
  return ar ? arText : en;
}
