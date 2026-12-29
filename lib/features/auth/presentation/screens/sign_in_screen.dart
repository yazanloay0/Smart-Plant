import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../core/session/session_provider.dart';
import '../../application/auth_controller.dart';
import '../auth_errors.dart';
import '../widgets/auth_brand_panel.dart';
import '../widgets/auth_form_kit.dart';
import '../../../../core/widgets/sp_tatreez.dart';
import '../widgets/google_button.dart';

class _Tx {
  const _Tx(this._l);
  final AppLocalizations _l;

  String get title => _l.letsGetStarted;
  String get emailLabel => _l.emailAddress;
  String get emailHint => _l.emailHint;
  String get passwordLabel => _l.password;
  String get passwordHint => _l.passwordHint;
  String get rememberMe => _l.rememberMe;
  String get forgotPassword => _l.forgotPassword;
  String get signIn => _l.signIn;
  String get submitting => _l.connectingGreenhouse;
  String get success => _l.welcomeElena;
  String get continueGoogle => _l.continueWithGoogle;
  String get orLabel => _l.or;
  String get noAccount => _l.dontHaveAccount;
  String get createAccount => _l.signUp;

  String get forgotModule => _l.forgotPasswordModule;
  String get googleModule => _l.googleSignInModule;
  String comingSoon(String module) => _l.moduleComingSoon(module);
}

class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;
  final FocusNode _passwordFocus = FocusNode();

  /// Why the server signed them out ('blocked'...), if that brought them here.
  String? _ended;

  void _takeEnded(String? code) {
    if (code == null) return;
    setState(() => _ended = code);
    ref.read(sessionEndedProvider.notifier).state = null;
  }

  @override
  void initState() {
    super.initState();
    final form = ref.read(authControllerProvider);
    _emailController = TextEditingController(text: form.email);
    _passwordController = TextEditingController(text: form.password);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _takeEnded(ref.read(sessionEndedProvider));
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  void _onFormChanged(SignInFormData? prev, SignInFormData next) {
    if (prev?.status != SignInStatus.success &&
        next.status == SignInStatus.success) {
      Future<void>.delayed(const Duration(milliseconds: 900), () {
        if (!mounted) return;
        final auth = ref.read(authControllerProvider.notifier);
        final result = auth.lastResult;
        if (result == null) return;
        final user = result.user;
        final appId = auth.appIdFor(user.email);
        ref
            .read(sessionProvider.notifier)
            .signInWith(result, appId: appId, remember: next.rememberMe);
        final role = roleFromApi(user.role);
        final messenger = ScaffoldMessenger.of(context);
        context.pushReplacement(homeRouteFor(role));
        if (auth.lastWasGoogle) showGoogleWelcome(messenger, context, result);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<SignInFormData>(authControllerProvider, _onFormChanged);
    ref.listen<String?>(sessionEndedProvider, (_, code) => _takeEnded(code));
    final form = ref.watch(authControllerProvider);
    final controller = ref.read(authControllerProvider.notifier);
    final l10n = AppLocalizations.of(context)!;
    final tx = _Tx(l10n);
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    String t(String en, String a) => ar ? a : en;
    final busy = form.status == SignInStatus.submitting;

    return AuthPage(
      panel: const AuthBrandPanel(),
      compactPanel: const AuthBrandPanel(compact: true),
      children: [
        AuthHeader(
          icon: Icons.eco_rounded,
          title: tx.signIn,
          subtitle: t('Sign in to carry on with your plants',
              'سجّل الدخول لتتابع رحلتك مع نباتاتك'),
        ),
        AuthField(
          label: tx.emailLabel,
          icon: Icons.mail_outline_rounded,
          hint: tx.emailHint,
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.email],
          onChanged: controller.onEmailChanged,
          trailing: AuthEmailTick(show: form.showEmailCheck),
        ),
        AuthField(
          label: tx.passwordLabel,
          icon: Icons.lock_outline_rounded,
          hint: tx.passwordHint,
          controller: _passwordController,
          focusNode: _passwordFocus,
          obscure: form.obscurePassword,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.password],
          onChanged: controller.onPasswordChanged,
          onSubmitted: (_) => controller.submit(),
          trailing: AuthEyeButton(
            hidden: form.obscurePassword,
            onTap: controller.toggleObscure,
          ),
        ),
        AuthError(
          text: switch (form.errorMessage ?? _ended) {
            final code? => authErrorText(context, code),
            null => null,
          },
        ),
        Row(
          children: [
            Expanded(
              child: AuthCheck(
                value: form.rememberMe,
                onTap: controller.toggleRemember,
                child: Text(
                  tx.rememberMe,
                  style: SpTypography.bodyMd.copyWith(color: SpPal.ink),
                ),
              ),
            ),
            TextButton(
              onPressed: () => context.push(
                AppRoutes.forgotPassword,
                extra: _emailController.text.trim(),
              ),
              style: TextButton.styleFrom(
                foregroundColor: SpPal.green,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                minimumSize: const Size(0, 32),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                tx.forgotPassword,
                style: SpTypography.labelLg.copyWith(
                  fontWeight: FontWeight.w800,
                  color: SpPal.green,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        AuthPrimaryButton(
          label: tx.signIn,
          submittingLabel: tx.submitting,
          successLabel: t('Welcome!', 'أهلاً بك!'),
          busy: busy,
          success: form.status == SignInStatus.success,
          onPressed: () => controller.submit(),
        ),
        AuthOrDivider(label: tx.orLabel),
        GoogleSignInButton(
          busy: busy,
          onPressed: () => controller.signInWithGoogle(),
        ),
        AuthSwitchLine(
          question: tx.noAccount,
          action: tx.createAccount,
          onTap: () => context.push(AppRoutes.signUp),
        ),
        AuthExtraLinks(
          links: [
            AuthExtraLink(
              key: const Key('browse-as-guest'),
              icon: Icons.explore_outlined,
              label: t('Look around without an account', 'التصفح دون حساب'),
              onTap: () => context.go(AppRoutes.home),
            ),
            AuthExtraLink(
              key: const Key('vendor-join'),
              icon: Icons.storefront_outlined,
              label: l10n.vendorJoinLink,
              strong: true,
              onTap: () => context.push(AppRoutes.vendorRegister),
            ),
          ],
        ),
      ],
    );
  }
}
