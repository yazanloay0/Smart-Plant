import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/auth_api.dart';
import '../../../core/router/app_router.dart' show rootNavigatorKey;
import '../../../core/session/session_provider.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/sp_tatreez.dart';
import 'auth_errors.dart';

/// "Change password" for any signed-in account (customer, company,
/// engineer, courier, admin), in two steps: first the current password
/// (checked by the server), then the new one. An account made with Google
/// that has no password yet skips straight to setting its first one.
///
/// [required]: for a Google account with no password, right after signing
/// in. The dialog can't be closed until a password is saved.
Future<void> showChangePassword(BuildContext context, {bool required = false}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: !required,
    builder: (_) => PopScope(
      canPop: !required,
      child: _ChangePasswordDialog(required: required),
    ),
  );
}

class _ChangePasswordDialog extends ConsumerStatefulWidget {
  const _ChangePasswordDialog({this.required = false});

  final bool required;

  @override
  ConsumerState<_ChangePasswordDialog> createState() =>
      _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends ConsumerState<_ChangePasswordDialog> {
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirm = TextEditingController();
  bool _show = false;
  bool _busy = false;
  String? _error;

  /// Null while asking the server; false for a Google-only account.
  bool? _hasPassword;

  /// 0: type the current password. 1: type the new one.
  int _step = 0;

  String get _token => ref.read(sessionProvider).token ?? '';

  @override
  void initState() {
    super.initState();
    final token = ref.read(sessionProvider).token;
    if (token == null) {
      _hasPassword = true;
      return;
    }
    AuthApi.me(token).then((u) {
      if (!mounted) return;
      setState(() {
        _hasPassword = u.hasPassword;
        if (!u.hasPassword) _step = 1;
      });
    }).catchError((Object _) {
      if (mounted) setState(() => _hasPassword = true);
    });
  }

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _confirm.dispose();
    super.dispose();
  }

  /// Step 1 → 2: the server checks the current password first.
  Future<void> _checkCurrent() async {
    if (_current.text.isEmpty) {
      setState(() => _error = 'no_password');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await AuthApi.checkPassword(_token, _current.text);
      if (!mounted) return;
      setState(() {
        _busy = false;
        _step = 1;
      });
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = e.code;
        });
      }
    }
  }

  Future<void> _save() async {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final first = _hasPassword == false;
    if (_next.text.length < 8) {
      setState(() => _error = 'short_password');
      return;
    }
    if (_next.text != _confirm.text) {
      setState(() => _error = 'mismatch');
      return;
    }
    if (_hasPassword == true && _next.text == _current.text) {
      setState(() => _error = 'same_password');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await AuthApi.changePassword(_token, _current.text, _next.text);
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop();
      messenger.showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: SpPal.green,
          content: Text(
            first
                ? (ar
                    ? 'تم حفظ كلمة المرور. يمكنك تسجيل الدخول باستخدام Google أو بالبريد الإلكتروني وكلمة المرور.'
                    : 'Password saved. Sign in with Google or with your email and password.')
                : (ar ? 'تم تغيير كلمة المرور.' : 'Password changed.'),
            style: SpTypography.bodyMd.copyWith(color: Colors.white),
          ),
        ),
      );
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = e.code;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    String t(String en, String a) => ar ? a : en;
    final first = _hasPassword == false;

    InputDecoration deco(String label, IconData icon) => InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: SpPal.muted, size: 20),
          suffixIcon: IconButton(
            tooltip: _show ? t('Hide', 'إخفاء') : t('Show', 'إظهار'),
            onPressed: () => setState(() => _show = !_show),
            icon: Icon(
              _show ? Icons.visibility_off_outlined : Icons.visibility_outlined,
              size: 20,
              color: SpPal.muted,
            ),
          ),
          filled: true,
          fillColor: SpPal.paper,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: kSpLine),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: kSpLine),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: SpPal.green, width: 1.6),
          ),
        );

    final strength = _next.text.length >= 12 &&
            RegExp(r'[0-9]').hasMatch(_next.text) &&
            RegExp(r'[A-Za-z]').hasMatch(_next.text)
        ? 2
        : _next.text.length >= 8
            ? 1
            : 0;

    final String title;
    final String subtitle;
    if (first) {
      title = t('Set a password', 'إنشاء كلمة مرور');
      subtitle = widget.required
          ? t('You signed in with Google. Choose a password for your account to go on (at least 8 characters).',
              'سجّلت الدخول باستخدام Google. اختر كلمة مرور لحسابك للمتابعة (8 أحرف على الأقل).')
          : t('You signed up with Google. Add a password to sign in with your email too.',
              'سجّلت الدخول باستخدام Google. أنشئ كلمة مرور لتتمكن من الدخول بالبريد الإلكتروني أيضاً.');
    } else if (_step == 0) {
      title = t('Change password', 'تغيير كلمة المرور');
      subtitle = t('Step 1 of 2 · First, your current password.',
          'الخطوة 1 من 2 · أدخل كلمة المرور الحالية.');
    } else {
      title = t('Change password', 'تغيير كلمة المرور');
      subtitle = t('Step 2 of 2 · Now the new one (at least 8 characters).',
          'الخطوة 2 من 2 · أدخل كلمة المرور الجديدة (8 أحرف على الأقل).');
    }

    final errorRow = _error == null
        ? const SizedBox.shrink()
        : Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Row(
              children: [
                const Icon(Icons.error_outline, size: 16, color: SpPal.red),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    authErrorText(context, _error!),
                    style: SpTypography.labelMd.copyWith(color: SpPal.red),
                  ),
                ),
              ],
            ),
          );

    // Step 1: only the current password.
    final stepCurrent = Column(
      key: const ValueKey('cp-step-1'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          key: const Key('cp-current'),
          controller: _current,
          autofocus: true,
          obscureText: !_show,
          onSubmitted: (_) => _busy ? null : _checkCurrent(),
          decoration: deco(
              t('Current password', 'كلمة المرور الحالية'), Icons.lock_outline),
        ),
        errorRow,
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: TextButton(
                onPressed: _busy ? null : () => Navigator.of(context).pop(),
                child: Text(t('Cancel', 'إلغاء')),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 2,
              child: SpInkButton(
                key: const Key('cp-next'),
                label: _busy
                    ? t('Checking…', 'جارٍ التحقق…')
                    : t('Next', 'التالي'),
                // Flips by itself in Arabic, so it points left there.
                icon: Icons.arrow_forward,
                expand: true,
                onPressed: _busy ? null : _checkCurrent,
              ),
            ),
          ],
        ),
      ],
    );

    // Step 2: the new password twice.
    final stepNew = Column(
      key: const ValueKey('cp-step-2'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!first)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: SpPal.green.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(Icons.verified_user_outlined,
                    size: 16, color: SpPal.green),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    t('Current password confirmed.',
                        'كلمة المرور الحالية صحيحة.'),
                    style: SpTypography.labelMd.copyWith(
                      color: SpPal.green,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        TextField(
          key: const Key('cp-new'),
          controller: _next,
          autofocus: true,
          obscureText: !_show,
          onChanged: (_) => setState(() {}),
          decoration: deco(
              t('New password', 'كلمة المرور الجديدة'), Icons.key_outlined),
        ),
        const SizedBox(height: 8),
        // Strength: three short bars.
        Row(
          children: [
            for (var i = 0; i < 3; i++) ...[
              if (i > 0) const SizedBox(width: 4),
              Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  height: 4,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(2),
                    color: _next.text.isEmpty || i > strength
                        ? kSpLine
                        : [SpPal.red, SpPal.amber, SpPal.green][strength],
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('cp-confirm'),
          controller: _confirm,
          obscureText: !_show,
          onSubmitted: (_) => _busy ? null : _save(),
          decoration: deco(
              t('Repeat the new password', 'تأكيد كلمة المرور الجديدة'),
              Icons.check_circle_outline),
        ),
        errorRow,
        const SizedBox(height: 16),
        Row(
          children: [
            // Required (right after a Google sign-in): no way out.
            if (!(first && widget.required))
              Expanded(
                child: TextButton(
                  onPressed: _busy
                      ? null
                      : first
                          ? () => Navigator.of(context).pop()
                          : () => setState(() {
                                _step = 0;
                                _error = null;
                              }),
                  child: Text(first ? t('Cancel', 'إلغاء') : t('Back', 'رجوع')),
                ),
              ),
            if (!(first && widget.required)) const SizedBox(width: 8),
            Expanded(
              flex: 2,
              child: SpInkButton(
                key: const Key('cp-save'),
                label: _busy ? t('Saving…', 'جارٍ الحفظ…') : t('Save', 'حفظ'),
                icon: Icons.check,
                expand: true,
                onPressed: _busy ? null : _save,
              ),
            ),
          ],
        ),
      ],
    );

    return Dialog(
      backgroundColor: SpPal.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
          child: _hasPassword == null
              ? const SizedBox(
                  height: 160,
                  child: Center(
                    child: CircularProgressIndicator(color: SpPal.green),
                  ),
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: SpPal.green.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child:
                              const Icon(Icons.lock_reset, color: SpPal.green),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                style: SpTypography.titleMd.copyWith(
                                  color: SpPal.ink,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              Text(
                                subtitle,
                                style: SpTypography.labelMd
                                    .copyWith(color: SpPal.muted),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (!first) ...[
                      const SizedBox(height: 14),
                      // Two-step progress bar.
                      Row(
                        children: [
                          for (var i = 0; i < 2; i++) ...[
                            if (i > 0) const SizedBox(width: 6),
                            Expanded(
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 250),
                                height: 4,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(2),
                                  color: i <= _step ? SpPal.green : kSpLine,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                    const SizedBox(height: 18),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      child: _step == 0 ? stepCurrent : stepNew,
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

/// Watches the signed-in account: one made with Google that has no
/// password yet (a new account, a sign-in, or a reopened app) gets the
/// required "choose a password" dialog. Call from the app's root build.
void askForMissingPassword(WidgetRef ref) {
  ref.listen<Session>(sessionProvider, (prev, next) {
    final token = next.token;
    if (token == null || token == prev?.token) return;
    _checkPassword(token, ref);
  });
  // Already signed in (a reopened app): check once too.
  final token = ref.read(sessionProvider).token;
  if (token != null) _checkPassword(token, ref);
}

/// The token last asked about, so one sign-in opens one dialog.
String? _askedToken;

Future<void> _checkPassword(String token, WidgetRef ref) async {
  if (_askedToken == token) return;
  _askedToken = token;
  try {
    final user = await AuthApi.me(token);
    if (user.hasPassword || ref.read(sessionProvider).token != token) return;
  } on Object {
    return; // Server down or signed out: nothing to ask now.
  }
  // Wait for the page after sign-in to be on screen.
  for (var i = 0; i < 20; i++) {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final ctx = rootNavigatorKey.currentContext;
    if (ctx != null && ctx.mounted) {
      if (ref.read(sessionProvider).token != token) return;
      showChangePassword(ctx, required: true);
      return;
    }
  }
}
