import 'package:flutter/widgets.dart';

/// Turns an error code from the auth forms or the server into a sentence in
/// the current language. Unknown codes fall back to a general message.
String authErrorText(BuildContext context, String code) {
  final ar = Localizations.localeOf(context).languageCode == 'ar';
  final (en, arText) = switch (code) {
    'bad_email' => (
        'Enter a valid email address, e.g. name@example.com.',
        'أدخل بريداً إلكترونياً صحيحاً، مثل name@example.com.'
      ),
    'no_password' => ('Enter your password.', 'أدخل كلمة المرور.'),
    'bad_credentials' => (
        'Wrong email or password.',
        'البريد الإلكتروني أو كلمة المرور غير صحيحة.'
      ),
    'email_taken' => (
        'An account with this email already exists. Sign in instead.',
        'يوجد حساب مسجّل بهذا البريد الإلكتروني. سجّل الدخول بدلاً من ذلك.'
      ),
    'bad_name' => ('Enter your full name.', 'أدخل اسمك الكامل.'),
    'short_password' => (
        'Password must be at least 8 characters.',
        'يجب أن تتكون كلمة المرور من 8 أحرف على الأقل.'
      ),
    'terms' => (
        'Please accept the Terms of Service to continue.',
        'يجب الموافقة على شروط الاستخدام للمتابعة.'
      ),
    'mismatch' => (
        'The two passwords do not match.',
        'كلمتا المرور غير متطابقتين.'
      ),
    'bad_code' => (
        'That code is not right. Check it and try again.',
        'الرمز غير صحيح. تحقق منه وحاول مرة أخرى.'
      ),
    'code_expired' => (
        'The code expired. Send a new one.',
        'انتهت صلاحية الرمز. اطلب رمزاً جديداً.'
      ),
    'bad_token' || 'no_token' => (
        'Your session has ended. Sign in again.',
        'انتهت الجلسة. يرجى تسجيل الدخول مجدداً.'
      ),
    'network' => (
        'Could not reach the SmartPlant server. Make sure it is running.',
        'تعذّر الاتصال بخادم سمارت بلانت. يرجى المحاولة لاحقاً.'
      ),
    'db_down' => (
        'The server could not reach the database. Try again shortly.',
        'تعذّر الوصول إلى قاعدة البيانات. يرجى المحاولة بعد قليل.'
      ),
    'wrong_password' => (
        'Your current password is not right.',
        'كلمة المرور الحالية غير صحيحة.'
      ),
    'blocked' => (
        'This account is blocked. Contact the SmartPlant team.',
        'تم حظر حسابك. يرجى التواصل مع إدارة سمارت بلانت.'
      ),
    'same_password' => (
        'The new password is the same as the old one.',
        'كلمة المرور الجديدة مطابقة للقديمة.'
      ),
    'mail_failed' => (
        'We could not send the email. Try again shortly.',
        'تعذّر إرسال البريد الإلكتروني. يرجى المحاولة بعد قليل.'
      ),
    'no_google' || 'google_unsupported' => (
        'Google sign-in is not available here yet.',
        'تسجيل الدخول باستخدام Google غير متاح هنا حالياً.'
      ),
    'google_cancelled' => (
        'Google sign-in was closed before finishing.',
        'أُغلقت نافذة Google قبل اكتمال تسجيل الدخول.'
      ),
    'bad_google' || 'google_failed' => (
        'Google could not confirm your account. Try again.',
        'لم يؤكد Google حسابك. يرجى المحاولة مرة أخرى.'
      ),
    _ => (
        'Something went wrong. Try again.',
        'حدث خطأ. يرجى المحاولة مرة أخرى.'
      ),
  };
  return ar ? arText : en;
}
