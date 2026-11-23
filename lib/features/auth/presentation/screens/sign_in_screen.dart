import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/sp_language_button.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../core/session/session_provider.dart';
import '../../../profile/application/account_controllers.dart';
import '../../application/auth_controller.dart';
import '../../../../core/widgets/sp_tatreez.dart';

const String _kLogoAsset = 'assets/images/logo_smart_planet.png';

/// Maps every text on this screen to the ARB keys that already exist in
/// the project (app_en.arb / app_ar.arb). No new keys are needed.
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
  String get continueApple => _l.continueWithApple;
  String get continueGoogle => _l.continueWithGoogle;
  String get orLabel => _l.or;
  String get noAccount => _l.dontHaveAccount;
  String get createAccount => _l.signUp;

  String get forgotModule => _l.forgotPasswordModule;
  String get appleModule => _l.appleSignInModule;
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

  @override
  void initState() {
    super.initState();
    final form = ref.read(authControllerProvider);
    _emailController = TextEditingController(text: form.email);
    _passwordController = TextEditingController(text: form.password);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  /// Success beat: the controller holds the welcome state for ~0.9 s, then
  /// this listener replaces the auth stack with the admin panel or the home
  /// shell, depending on the signed-in account.
  void _onFormChanged(SignInFormData? prev, SignInFormData next) {
    if (prev?.status != SignInStatus.success &&
        next.status == SignInStatus.success) {
      Future<void>.delayed(const Duration(milliseconds: 900), () {
        if (!mounted) return;
        final session = ref.read(sessionProvider.notifier);
        final staff = ref
            .read(authControllerProvider.notifier)
            .staffAccountFor(next.email);
        if (staff == null) {
          session.signInCustomer(ref.read(profileProvider).name);
          context.pushReplacement(AppRoutes.home);
          return;
        }
        session.signIn(staff.role, staff.name, staff.id);
        context.pushReplacement(switch (staff.role) {
          SessionRole.admin => AppRoutes.admin,
          SessionRole.expert => AppRoutes.expertHome,
          SessionRole.courier => AppRoutes.courierHome,
          SessionRole.vendor => AppRoutes.vendorHome,
          SessionRole.customer => AppRoutes.home,
        });
      });
    }
  }

  void _showComingSoon(String module) {
    final tx = _Tx(AppLocalizations.of(context)!);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: SpPal.ink,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          content: Text(
            tx.comingSoon(module),
            style: SpTypography.bodyMd.copyWith(color: Colors.white),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<SignInFormData>(authControllerProvider, _onFormChanged);
    final form = ref.watch(authControllerProvider);
    final controller = ref.read(authControllerProvider.notifier);
    final tx = _Tx(AppLocalizations.of(context)!);

    return Scaffold(
      backgroundColor: SpPal.paper,
      body: SafeArea(
        child: Column(
          children: [
            // Tatreez strip across the top of the whole page.
            const SpTatreezBand(),
            // Back + language stay pinned at the top.
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 20, 0),
              child: Row(
                children: [
                  if (context.canPop())
                    IconButton(
                      onPressed: () => context.pop(),
                      // arrow_back mirrors automatically in RTL.
                      icon: const Icon(Icons.arrow_back),
                      color: SpPal.ink,
                    )
                  else
                    const SizedBox(width: 8),
                  const Spacer(),
                  const SpLanguageButton(),
                ],
              ),
            ),
            // The form scrolls (keyboard-safe) and sits centred on tall phones.
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: math.max(0.0, constraints.maxHeight - 32),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const _HeroSection(),
                        const SizedBox(height: 24),
                        _SignInCard(
                          form: form,
                          controller: controller,
                          emailController: _emailController,
                          passwordController: _passwordController,
                          passwordFocus: _passwordFocus,
                          onForgotPassword: () =>
                              _showComingSoon(tx.forgotModule),
                          onApple: () => _showComingSoon(tx.appleModule),
                          onGoogle: () => _showComingSoon(tx.googleModule),
                        ),
                        const SizedBox(height: 20),
                        const _SignUpFooter(),
                        const SizedBox(height: 12),
                        Center(
                          child: TextButton.icon(
                            key: const Key('vendor-join'),
                            onPressed: () =>
                                context.push(AppRoutes.vendorRegister),
                            icon: const Icon(
                              Icons.storefront_outlined,
                              size: 18,
                              color: SpPal.green,
                            ),
                            label: Text(
                              AppLocalizations.of(context)!.vendorJoinLink,
                              style: SpTypography.labelLg.copyWith(
                                color: SpPal.green,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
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
}

// -----------------------------------------------------------------------------
// Hero: logo + headline + small tatreez rule
// -----------------------------------------------------------------------------
class _HeroSection extends StatelessWidget {
  const _HeroSection();

  @override
  Widget build(BuildContext context) {
    final tx = _Tx(AppLocalizations.of(context)!);

    return Column(
      children: [
        Image.asset(
          _kLogoAsset,
          height: 52,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) =>
              const Icon(Icons.eco, size: 40, color: SpPal.green),
        ),
        const SizedBox(height: 18),
        Text(
          tx.title,
          textAlign: TextAlign.center,
          style: SpTypography.headlineLgMobile.copyWith(
            color: SpPal.ink,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 12),
        const SizedBox(width: 200, child: SpTatreezBand(cell: 2.5)),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// Sign-in card: double frame, like an embroidered panel
// -----------------------------------------------------------------------------
class _SignInCard extends StatelessWidget {
  const _SignInCard({
    required this.form,
    required this.controller,
    required this.emailController,
    required this.passwordController,
    required this.passwordFocus,
    required this.onForgotPassword,
    required this.onApple,
    required this.onGoogle,
  });

  final SignInFormData form;
  final AuthController controller;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final FocusNode passwordFocus;
  final VoidCallback onForgotPassword;
  final VoidCallback onApple;
  final VoidCallback onGoogle;

  @override
  Widget build(BuildContext context) {
    final tx = _Tx(AppLocalizations.of(context)!);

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
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Field(
              label: tx.emailLabel,
              icon: Icons.mail_outlined,
              hint: tx.emailHint,
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              onChanged: controller.onEmailChanged,
              trailing: AnimatedOpacity(
                duration: const Duration(milliseconds: 200),
                opacity: form.showEmailCheck ? 1 : 0,
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: SpPal.green,
                  ),
                  child: const Icon(Icons.check, size: 14, color: Colors.white),
                ),
              ),
            ),
            const SizedBox(height: 16),
            _Field(
              label: tx.passwordLabel,
              icon: Icons.lock_outlined,
              hint: tx.passwordHint,
              controller: passwordController,
              focusNode: passwordFocus,
              obscure: form.obscurePassword,
              textInputAction: TextInputAction.done,
              onChanged: controller.onPasswordChanged,
              onSubmitted: (_) => controller.submit(),
              trailing: InkWell(
                customBorder: const CircleBorder(),
                onTap: controller.toggleObscure,
                child: SizedBox(
                  width: 32,
                  height: 32,
                  child: Icon(
                    form.obscurePassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: 20,
                    color: SpPal.muted,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            if (form.errorMessage != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline, size: 16, color: SpPal.red),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        form.errorMessage!,
                        style: SpTypography.labelSm.copyWith(color: SpPal.red),
                      ),
                    ),
                  ],
                ),
              ),
            _UtilityRow(
              rememberMe: form.rememberMe,
              onRememberChanged: controller.toggleRemember,
              onForgotPassword: onForgotPassword,
            ),
            const SizedBox(height: 14),
            _PrimaryButton(
              label: tx.signIn,
              submittingLabel: tx.submitting,
              successLabel: tx.success,
              busy: form.status == SignInStatus.submitting,
              success: form.status == SignInStatus.success,
              onPressed: () => controller.submit(),
            ),
            const SizedBox(height: 18),
            _OrDivider(label: tx.orLabel),
            const SizedBox(height: 14),
            _SocialButton(
              label: tx.continueApple,
              leading: const Icon(Icons.apple, size: 24, color: SpPal.ink),
              onTap: onApple,
            ),
            const SizedBox(height: 10),
            _SocialButton(
              label: tx.continueGoogle,
              leading: Text(
                'G',
                style: SpTypography.labelLg.copyWith(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: SpPal.red,
                ),
              ),
              onTap: onGoogle,
            ),
          ],
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Local widgets (styled for this identity, fully localised, RTL-safe)
// -----------------------------------------------------------------------------
class _Field extends StatelessWidget {
  const _Field({
    required this.label,
    required this.icon,
    required this.hint,
    required this.controller,
    this.focusNode,
    this.obscure = false,
    this.keyboardType,
    this.textInputAction,
    this.onChanged,
    this.onSubmitted,
    this.trailing,
  });

  final String label;
  final IconData icon;
  final String hint;
  final TextEditingController controller;
  final FocusNode? focusNode;
  final bool obscure;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final Widget? trailing;

  OutlineInputBorder _border(Color c, double w) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: c, width: w),
      );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: SpTypography.labelMd.copyWith(
            color: SpPal.ink,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          focusNode: focusNode,
          obscureText: obscure,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          cursorColor: SpPal.green,
          style: SpTypography.bodyLg.copyWith(color: SpPal.ink),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: SpTypography.bodyMd.copyWith(
              color: SpPal.muted.withValues(alpha: 0.7),
            ),
            prefixIcon: Icon(icon, size: 20, color: SpPal.red),
            suffixIcon: trailing == null
                ? null
                : Padding(
                    padding: const EdgeInsetsDirectional.only(end: 10),
                    child: trailing,
                  ),
            suffixIconConstraints:
                const BoxConstraints(minWidth: 0, minHeight: 0),
            filled: true,
            fillColor: SpPal.paper,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            enabledBorder: _border(SpPal.ink, 1.2),
            focusedBorder: _border(SpPal.green, 2),
            border: _border(SpPal.ink, 1.2),
          ),
        ),
      ],
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({
    required this.label,
    required this.submittingLabel,
    required this.successLabel,
    required this.busy,
    required this.success,
    required this.onPressed,
  });

  final String label;
  final String submittingLabel;
  final String successLabel;
  final bool busy;
  final bool success;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    const radius = BorderRadius.all(Radius.circular(12));
    final shown = success ? successLabel : (busy ? submittingLabel : label);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: SpPal.ink,
            offset: Offset(isRtl ? -4 : 4, 4),
            blurRadius: 0,
          ),
        ],
      ),
      child: Material(
        color: SpPal.green,
        shape: const RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: SpPal.ink, width: 1.5),
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: (busy || success) ? null : onPressed,
          child: SizedBox(
            height: 54,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (busy)
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.4,
                      color: Colors.white,
                    ),
                  )
                else if (success)
                  const Icon(Icons.check_circle, size: 20, color: Colors.white),
                if (busy || success) const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    shown,
                    overflow: TextOverflow.ellipsis,
                    style: SpTypography.labelLg.copyWith(
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OrDivider extends StatelessWidget {
  const _OrDivider({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final line = Expanded(
      child: Container(height: 1, color: SpPal.ink.withValues(alpha: 0.25)),
    );
    return Row(
      children: [
        line,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            label,
            style: SpTypography.labelMd.copyWith(
              color: SpPal.muted,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        line,
      ],
    );
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({
    required this.label,
    required this.leading,
    required this.onTap,
  });

  final String label;
  final Widget leading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.all(Radius.circular(12));

    return Material(
      color: SpPal.card,
      shape: const RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: SpPal.ink, width: 1.5),
      ),
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: SizedBox(
          height: 50,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(width: 26, child: Center(child: leading)),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: SpTypography.labelLg.copyWith(
                    fontWeight: FontWeight.w700,
                    color: SpPal.ink,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Remember-me checkbox + Forgot-password link row.
class _UtilityRow extends StatelessWidget {
  const _UtilityRow({
    required this.rememberMe,
    required this.onRememberChanged,
    required this.onForgotPassword,
  });

  final bool rememberMe;
  final VoidCallback onRememberChanged;
  final VoidCallback onForgotPassword;

  @override
  Widget build(BuildContext context) {
    final tx = _Tx(AppLocalizations.of(context)!);

    return Row(
      children: [
        SizedBox(
          width: 20,
          height: 20,
          child: Checkbox(
            value: rememberMe,
            onChanged: (_) => onRememberChanged(),
            activeColor: SpPal.green,
            checkColor: Colors.white,
            side: const BorderSide(color: SpPal.ink, width: 1.5),
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: GestureDetector(
            onTap: onRememberChanged,
            behavior: HitTestBehavior.opaque,
            child: Text(
              tx.rememberMe,
              style: SpTypography.bodyMd.copyWith(color: SpPal.muted),
            ),
          ),
        ),
        const Spacer(),
        TextButton(
          onPressed: onForgotPassword,
          style: TextButton.styleFrom(
            foregroundColor: SpPal.red,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            minimumSize: const Size(0, 32),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(
            tx.forgotPassword,
            style: SpTypography.labelLg.copyWith(
              fontWeight: FontWeight.w800,
              color: SpPal.red,
            ),
          ),
        ),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// Footer
// -----------------------------------------------------------------------------
class _SignUpFooter extends StatelessWidget {
  const _SignUpFooter();

  @override
  Widget build(BuildContext context) {
    final tx = _Tx(AppLocalizations.of(context)!);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(
          child: Text(
            tx.noAccount,
            style: SpTypography.bodyMd.copyWith(color: SpPal.muted),
          ),
        ),
        const SizedBox(width: 4),
        TextButton(
          onPressed: () => context.push(AppRoutes.signUp),
          style: TextButton.styleFrom(
            foregroundColor: SpPal.red,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            minimumSize: const Size(0, 32),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(
            tx.createAccount,
            style: SpTypography.labelLg.copyWith(
              fontWeight: FontWeight.w800,
              color: SpPal.red,
              decoration: TextDecoration.underline,
              decorationColor: SpPal.red,
            ),
          ),
        ),
      ],
    );
  }
}
