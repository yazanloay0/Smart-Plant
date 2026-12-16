import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/sp_language_button.dart';
import '../../../../core/widgets/sp_tatreez.dart';
import '../../application/password_reset.dart';
import '../auth_errors.dart';
import '../widgets/sp_text_field.dart';

/// Forgot password: email -> 6-digit code -> new password -> done.
///
/// There is no mail server yet, so the code is shown on screen in a box
/// labelled as the demo stand-in for the email.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key, this.email});

  /// Pre-filled from the sign-in form when available.
  final String? email;

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  late final _email = TextEditingController(text: widget.email ?? '');
  final _code = TextEditingController();
  final _pass = TextEditingController();
  final _confirm = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    _pass.dispose();
    _confirm.dispose();
    super.dispose();
  }

  bool get _ar => Localizations.localeOf(context).languageCode == 'ar';
  String _t(String en, String ar) => _ar ? ar : en;

  void _back(ResetState s) {
    if (s.step == ResetStep.code || s.step == ResetStep.newPassword) {
      ref.read(resetControllerProvider.notifier).back();
    } else if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.signIn);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(resetControllerProvider);
    final c = ref.read(resetControllerProvider.notifier);

    final (title, body) = switch (s.step) {
      ResetStep.email => (
          _t('Forgot your password?', 'نسيت كلمة المرور؟'),
          _t('Enter your account email and we will send you a 6-digit code.',
              'أدخل البريد الإلكتروني لحسابك وسنرسل إليك رمزاً من 6 أرقام.'),
        ),
      ResetStep.code => (
          _t('Check your email', 'تحقق من بريدك الإلكتروني'),
          _t('We sent a code to ${s.email}. It works for 10 minutes.',
              'أرسلنا رمزاً إلى \u202A${s.email}\u202C. الرمز صالح لمدة 10 دقائق.'),
        ),
      ResetStep.newPassword => (
          _t('Choose a new password', 'اختر كلمة مرور جديدة'),
          _t('Use 8 characters or more.', 'استخدم 8 أحرف أو أكثر.'),
        ),
      ResetStep.done => (
          _t('Password changed', 'تم تغيير كلمة المرور'),
          _t('Sign in with your new password.',
              'سجّل الدخول باستخدام كلمة المرور الجديدة.'),
        ),
    };

    return Scaffold(
      backgroundColor: SpPal.paper,
      body: SafeArea(
        child: Column(
          children: [
            const SpTatreezBand(),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 20, 0),
              child: Row(
                children: [
                  if (s.step != ResetStep.done)
                    IconButton(
                      onPressed: () => _back(s),
                      icon: const Icon(Icons.arrow_back),
                      color: SpPal.ink,
                    ),
                  const Spacer(),
                  const SpLanguageButton(),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 460),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 12),
                        _StepDots(step: s.step),
                        const SizedBox(height: 22),
                        Center(
                          child: Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: s.step == ResetStep.done
                                  ? SpPal.green
                                  : SpPal.stone,
                            ),
                            child: Icon(
                              switch (s.step) {
                                ResetStep.email => Icons.lock_reset,
                                ResetStep.code =>
                                  Icons.mark_email_read_outlined,
                                ResetStep.newPassword => Icons.key_outlined,
                                ResetStep.done => Icons.check,
                              },
                              size: 30,
                              color: s.step == ResetStep.done
                                  ? Colors.white
                                  : SpPal.ink,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          title,
                          textAlign: TextAlign.center,
                          style: SpTypography.headlineLgMobile.copyWith(
                            color: SpPal.ink,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          body,
                          textAlign: TextAlign.center,
                          style: SpTypography.bodyMd
                              .copyWith(color: SpPal.muted, height: 1.5),
                        ),
                        const SizedBox(height: 12),
                        const Center(
                          child: SizedBox(
                            width: 160,
                            child: SpTatreezBand(cell: 2.2),
                          ),
                        ),
                        const SizedBox(height: 22),
                        _Card(
                          child: switch (s.step) {
                            ResetStep.email => _emailStep(s, c),
                            ResetStep.code => _codeStep(s, c),
                            ResetStep.newPassword => _passwordStep(s, c),
                            ResetStep.done => _doneStep(),
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _error(ResetState s) {
    if (s.error == null) return const SizedBox.shrink();
    final text = authErrorText(context, s.error!);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        children: [
          const Icon(Icons.error_outline, size: 18, color: SpPal.red),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: SpTypography.bodyMd.copyWith(color: SpPal.red),
            ),
          ),
        ],
      ),
    );
  }

  Widget _button(String label, VoidCallback? onTap, {bool busy = false}) {
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: SpInkButton(
        label: busy ? _t('Please wait...', 'لحظة...') : label,
        onPressed: busy ? null : onTap,
        expand: true,
      ),
    );
  }

  Widget _emailStep(ResetState s, ResetController c) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SpTextField(
          label: _t('Email', 'البريد الإلكتروني'),
          icon: Icons.mail_outlined,
          hint: 'name@example.com',
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => c.sendCode(_email.text),
        ),
        _error(s),
        _button(_t('Send code', 'إرسال الرمز'), () => c.sendCode(_email.text),
            busy: s.busy),
      ],
    );
  }

  Widget _codeStep(ResetState s, ResetController c) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Demo stand-in for the email until the backend sends real mail.
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: SpPal.amber.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: SpPal.amber.withValues(alpha: 0.4)),
          ),
          child: Row(
            children: [
              const Icon(Icons.science_outlined, size: 18, color: SpPal.amber),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  s.code == null
                      ? _t(
                          'Demo version: if an account uses this email, its code was created on the server.',
                          'نسخة تجريبية: إذا كان هناك حساب بهذا البريد الإلكتروني، فقد أُنشئ الرمز على الخادم.')
                      : _t(
                          'Demo version: the email isn\'t sent yet. Your code is',
                          'نسخة تجريبية: لم يتم تفعيل إرسال البريد بعد. الرمز هو'),
                  style: SpTypography.labelMd.copyWith(color: SpPal.ink),
                ),
              ),
              const SizedBox(width: 8),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  s.code ?? '',
                  style: SpTypography.titleMd.copyWith(
                    color: SpPal.ink,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Directionality(
          textDirection: TextDirection.ltr,
          child: TextField(
            controller: _code,
            autofocus: true,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            maxLength: 6,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onSubmitted: (_) => c.checkCode(_code.text),
            style: SpTypography.headlineLgMobile.copyWith(
              letterSpacing: 10,
              color: SpPal.ink,
            ),
            decoration: InputDecoration(
              counterText: '',
              hintText: '------',
              filled: true,
              fillColor: SpPal.paper,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: kSpLine),
              ),
            ),
          ),
        ),
        _error(s),
        _button(_t('Confirm', 'تأكيد'), () => c.checkCode(_code.text),
            busy: s.busy),
        const SizedBox(height: 6),
        TextButton(
          onPressed: s.busy
              ? null
              : () {
                  _code.clear();
                  c.resend();
                },
          child: Text(
            _t('Send a new code', 'إرسال رمز جديد'),
            style: SpTypography.labelLg.copyWith(color: SpPal.green),
          ),
        ),
      ],
    );
  }

  Widget _passwordStep(ResetState s, ResetController c) {
    final eye = IconButton(
      onPressed: () => setState(() => _obscure = !_obscure),
      icon: Icon(
        _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
        size: 20,
        color: SpPal.muted,
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SpTextField(
          label: _t('New password', 'كلمة المرور الجديدة'),
          icon: Icons.lock_outlined,
          controller: _pass,
          obscure: _obscure,
          textInputAction: TextInputAction.next,
          trailing: eye,
        ),
        const SizedBox(height: 14),
        SpTextField(
          label: _t('Confirm password', 'تأكيد كلمة المرور'),
          icon: Icons.lock_outlined,
          controller: _confirm,
          obscure: _obscure,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => c.savePassword(_pass.text, _confirm.text),
        ),
        _error(s),
        _button(
          _t('Save password', 'حفظ كلمة المرور'),
          () => c.savePassword(_pass.text, _confirm.text),
          busy: s.busy,
        ),
      ],
    );
  }

  Widget _doneStep() {
    return SpInkButton(
      label: _t('Back to sign in', 'العودة إلى تسجيل الدخول'),
      icon: Icons.login,
      expand: true,
      onPressed: () => context.go(AppRoutes.signIn),
    );
  }
}

/// Same double frame as the sign-in card.
class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: SpPal.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: SpPal.ink, width: 1.5),
      ),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: SpPal.red.withValues(alpha: 0.55),
          ),
        ),
        child: child,
      ),
    );
  }
}

class _StepDots extends StatelessWidget {
  const _StepDots({required this.step});

  final ResetStep step;

  @override
  Widget build(BuildContext context) {
    final i = step.index;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var k = 0; k < 3; k++) ...[
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: k == i ? 26 : 10,
            height: 10,
            decoration: BoxDecoration(
              color: k <= i ? SpPal.red : SpPal.stone,
              borderRadius: BorderRadius.circular(5),
            ),
          ),
          if (k < 2) const SizedBox(width: 6),
        ],
      ],
    );
  }
}
