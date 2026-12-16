import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/session/session_provider.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/sp_tatreez.dart';

// A visitor can look around the whole app without an account. Only what
// needs one (ordering, chatting, commenting, a garden of your own...) asks
// them to sign in or create an account, at that moment.

bool _ar(BuildContext c) => Localizations.localeOf(c).languageCode == 'ar';
String _t(BuildContext c, String en, String ar) => _ar(c) ? ar : en;

/// True when someone is signed in. Otherwise shows "sign in or create an
/// account" (saying [why]) and returns false, so the caller stops:
///
///   if (!ensureAccount(context, ref, why: 'to order')) return;
bool ensureAccount(BuildContext context, WidgetRef ref, {String? why}) {
  if (ref.read(sessionProvider).signedIn) return true;
  showAccountSheet(context, why: why);
  return false;
}

/// The "you need an account for this" window.
Future<void> showAccountSheet(BuildContext context, {String? why}) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Material(
          color: SpPal.paper,
          borderRadius: BorderRadius.circular(22),
          clipBehavior: Clip.antiAlias,
          child: _AccountPrompt(
            why: why,
            onDone: () => Navigator.of(dialogContext).pop(),
          ),
        ),
      ),
    ),
  );
}

/// In place of a page that is personal (my garden, my profile) when nobody
/// is signed in.
class AccountGate extends StatelessWidget {
  const AccountGate({
    super.key,
    required this.icon,
    required this.title,
    required this.why,
  });

  final IconData icon;
  final String title;
  final String why;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: SpPal.paper,
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Container(
                decoration: spInkCard(radius: 22),
                clipBehavior: Clip.antiAlias,
                child: _AccountPrompt(icon: icon, title: title, why: why),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AccountPrompt extends StatelessWidget {
  const _AccountPrompt({this.icon, this.title, this.why, this.onDone});

  final IconData? icon;
  final String? title;
  final String? why;

  /// Closes the window first (when shown as one).
  final VoidCallback? onDone;

  @override
  Widget build(BuildContext context) {
    void go(String route) {
      final router = GoRouter.of(context);
      onDone?.call();
      router.push(route);
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(22, 26, 22, 18),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF24543A), Color(0xFF3B7A50)],
            ),
          ),
          child: Column(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon ?? Icons.lock_open_rounded,
                    color: Colors.white, size: 32),
              ),
              const SizedBox(height: 12),
              Text(
                title ??
                    _t(context, 'You need an account',
                        'تحتاج إلى حساب لهذه الخطوة'),
                textAlign: TextAlign.center,
                style: SpTypography.headlineMd.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                why ??
                    _t(context, 'Sign in or create a free account to go on.',
                        'سجّل الدخول أو أنشئ حساباً مجانياً للمتابعة.'),
                textAlign: TextAlign.center,
                style: SpTypography.bodyMd.copyWith(
                  color: Colors.white.withValues(alpha: 0.9),
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
        SpTatreezBand(
          cell: 2,
          pattern: SpTatreezPattern.diamond,
          tint: SpPal.red.withValues(alpha: 0.5),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SpInkButton(
                key: const Key('gate-sign-up'),
                label: _t(context, 'Create a free account', 'إنشاء حساب مجاني'),
                icon: Icons.person_add_alt_1_outlined,
                expand: true,
                onPressed: () => go(AppRoutes.signUp),
              ),
              const SizedBox(height: 10),
              SpInkButton(
                key: const Key('gate-sign-in'),
                label: _t(context, 'I have an account: sign in',
                    'لدي حساب: تسجيل الدخول'),
                icon: Icons.login,
                color: SpPal.card,
                textColor: SpPal.green,
                expand: true,
                onPressed: () => go(AppRoutes.signIn),
              ),
              if (onDone != null) ...[
                const SizedBox(height: 6),
                TextButton(
                  onPressed: onDone,
                  child: Text(
                    _t(context, 'Keep looking around', 'متابعة التصفح'),
                    style: SpTypography.labelLg.copyWith(color: SpPal.muted),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
