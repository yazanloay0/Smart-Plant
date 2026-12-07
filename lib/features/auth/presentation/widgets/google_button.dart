import 'package:flutter/material.dart';

import '../../../../core/api/auth_api.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/sp_tatreez.dart';

/// After a Google sign-in, tells the person what happened: a new account
/// was made for them, or they are back in their existing one. From the
/// sign-up page ([fromSignUp]) an existing account is said plainly, since
/// they meant to make a new one.
void showGoogleWelcome(
  ScaffoldMessengerState messenger,
  BuildContext context,
  AuthResult result, {
  bool fromSignUp = false,
}) {
  final ar = Localizations.localeOf(context).languageCode == 'ar';
  final name = result.user.name.split(' ').first;
  final email = result.user.email;
  final existing = !result.created && fromSignUp;
  final String text;
  if (result.created) {
    text = ar
        ? 'أهلاً $name! تم إنشاء حساب جديد لك باستخدام Google. يمكنك استكمال بياناتك (الهاتف والعنوان) من الملف الشخصي.'
        : 'Welcome, $name! We made you a new account with Google. You can add your phone and address in your profile.';
  } else if (existing) {
    text = ar
        ? 'لديك حساب مسجّل بهذا البريد الإلكتروني ($email)، لذلك تم تسجيل دخولك إليه دون إنشاء حساب جديد.'
        : 'You already have an account with this email ($email), so we signed you in to it instead of making a new one.';
  } else {
    text = ar
        ? 'مرحباً بعودتك يا $name، تم تسجيل الدخول باستخدام Google.'
        : 'Welcome back, $name. You signed in with Google.';
  }
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: existing ? SpPal.ink : SpPal.green,
        duration: Duration(seconds: result.created || existing ? 7 : 4),
        content: Row(
          children: [
            Icon(
              result.created
                  ? Icons.celebration_outlined
                  : existing
                      ? Icons.info_outline
                      : Icons.check_circle,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                text,
                style: SpTypography.bodyMd.copyWith(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
}

/// "Continue with Google": white button with the coloured G, as Google asks
/// sign-in buttons to look.
class GoogleSignInButton extends StatelessWidget {
  const GoogleSignInButton({
    super.key,
    required this.onPressed,
    this.busy = false,
  });

  final VoidCallback? onPressed;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    return SizedBox(
      height: 50,
      child: OutlinedButton(
        key: const Key('google-sign-in'),
        onPressed: busy ? null : onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          side: const BorderSide(color: Color(0xFFDADCE0)),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (busy)
              const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else
              const _GoogleG(),
            const SizedBox(width: 10),
            Text(
              ar ? 'المتابعة باستخدام Google' : 'Continue with Google',
              style: SpTypography.labelLg.copyWith(
                color: const Color(0xFF3C4043),
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The four-colour G, drawn (no image file needed).
class _GoogleG extends StatelessWidget {
  const _GoogleG();

  @override
  Widget build(BuildContext context) => const SizedBox(
      width: 20, height: 20, child: CustomPaint(painter: _GPainter()));
}

class _GPainter extends CustomPainter {
  const _GPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final stroke = w * 0.2;
    final rect =
        Rect.fromCircle(center: Offset(w / 2, w / 2), radius: (w - stroke) / 2);
    Paint p(Color c) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    const deg = 3.14159265 / 180;
    // Blue (right), green (bottom), yellow (left-bottom), red (top).
    canvas.drawArc(
        rect, -10 * deg, 55 * deg, false, p(const Color(0xFF4285F4)));
    canvas.drawArc(rect, 45 * deg, 90 * deg, false, p(const Color(0xFF34A853)));
    canvas.drawArc(
        rect, 135 * deg, 70 * deg, false, p(const Color(0xFFFBBC05)));
    canvas.drawArc(
        rect, 205 * deg, 110 * deg, false, p(const Color(0xFFEA4335)));
    // The bar of the G.
    canvas.drawLine(
      Offset(w / 2, w / 2),
      Offset(w - stroke / 2, w / 2),
      p(const Color(0xFF4285F4))..strokeCap = StrokeCap.square,
    );
  }

  @override
  bool shouldRepaint(_GPainter oldDelegate) => false;
}
