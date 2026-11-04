import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../application/auth_controller.dart';
import '../widgets/auth_cta.dart';
import '../widgets/social_button.dart';
import '../widgets/sp_text_field.dart';

const Color _kErrorRed = Color(0xFFBA1A1A);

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

  void _onFormChanged(SignInFormData? prev, SignInFormData next) {
    if (prev?.status != SignInStatus.success &&
        next.status == SignInStatus.success) {
      final email = next.email.trim().toLowerCase();

      Future<void>.delayed(const Duration(milliseconds: 900), () {
        if (!mounted) return;

        if (email == 'admin@smartplant.com') {
          context.go(AppRoutes.admin);
        } else {
          context.go(AppRoutes.home);
        }
      });
    }
  }

  void _showModuleStub(String module) {
    final l10n = AppLocalizations.of(context)!;

    final message = switch (module) {
      'forgot' => l10n.forgotPasswordModule,
      'apple' => l10n.appleSignInModule,
      _ => l10n.googleSignInModule,
    };

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: SpColors.onSurface,
          content: Text(
            message,
            style: SpTypography.bodyMd.copyWith(
              color: SpColors.surfaceContainerLowest,
            ),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<SignInFormData>(
      authControllerProvider,
      _onFormChanged,
    );

    final form = ref.watch(authControllerProvider);
    final controller = ref.read(authControllerProvider.notifier);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: SpColors.surface,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _HeroSection(),
              const SizedBox(height: 20),
              _SignInCard(
                form: form,
                controller: controller,
                emailController: _emailController,
                passwordController: _passwordController,
                passwordFocus: _passwordFocus,
                onForgotPassword: () => _showModuleStub('forgot'),
                onApple: () => _showModuleStub('apple'),
                onGoogle: () => _showModuleStub('google'),
              ),
              const SizedBox(height: 20),
              const _SignUpFooter(),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroSection extends StatelessWidget {
  const _HeroSection();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: SpColors.surfaceContainerLowest,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                offset: const Offset(0, 4),
                blurRadius: 12,
              ),
            ],
          ),
          child: const Icon(
            Icons.local_florist,
            size: 32,
            color: SpColors.primary,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          l10n.letsGetStarted,
          textAlign: TextAlign.center,
          style: SpTypography.headlineLgMobile.copyWith(
            color: SpColors.onSurface,
          ),
        ),
      ],
    );
  }
}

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
    final l10n = AppLocalizations.of(context)!;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: SpColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            offset: const Offset(0, 4),
            blurRadius: 12,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SpTextField(
            label: l10n.emailAddress,
            icon: Icons.mail_outlined,
            hint: l10n.emailHint,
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
                margin: const EdgeInsets.only(left: 8),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: SpColors.primary,
                ),
                child: const Icon(
                  Icons.check,
                  size: 14,
                  color: SpColors.onPrimary,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          SpTextField(
            label: l10n.password,
            icon: Icons.lock_outlined,
            hint: l10n.passwordHint,
            controller: passwordController,
            focusNode: passwordFocus,
            obscure: form.obscurePassword,
            textInputAction: TextInputAction.done,
            onChanged: controller.onPasswordChanged,
            onSubmitted: (_) => controller.submit(),
            trailing: Material(
              color: Colors.transparent,
              shape: const CircleBorder(),
              child: InkWell(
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
                    color: SpColors.outline,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          if (form.errorMessage != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 14,
                    color: _kErrorRed,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      form.errorMessage!,
                      style: SpTypography.labelSm.copyWith(
                        color: _kErrorRed,
                      ),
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
          const SizedBox(height: 8),
          AuthCta(
            label: l10n.signIn,
            submittingLabel: l10n.connectingGreenhouse,
            successLabel: l10n.welcomeElena,
            busy: form.status == SignInStatus.submitting,
            success: form.status == SignInStatus.success,
            onPressed: () => controller.submit(),
          ),
          const SizedBox(height: 16),
          OrDivider(),
          const SizedBox(height: 10),
          SocialButton(
            label: l10n.continueWithApple,
            svgData: kAppleLogoSvg,
            // Monochrome logo - tint from the theme, not the hardcoded fill.
            monochromeTint: SpColors.onSurface,
            onTap: onApple,
          ),
          const SizedBox(height: 10),
          SocialButton(
            label: l10n.continueWithGoogle,
            svgData: kGoogleLogoSvg,
            onTap: onGoogle,
          ),
        ],
      ),
    );
  }
}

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
    final l10n = AppLocalizations.of(context)!;

    return Row(
      children: [
        SizedBox(
          width: 20,
          height: 20,
          child: Checkbox(
            value: rememberMe,
            onChanged: (_) => onRememberChanged(),
            activeColor: SpColors.primary,
            side: const BorderSide(
              color: SpColors.outlineVariant,
              width: 1.5,
            ),
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: onRememberChanged,
          behavior: HitTestBehavior.opaque,
          child: Text(
            l10n.rememberMe,
            style: SpTypography.bodyMd.copyWith(
              color: SpColors.onSurfaceVariant,
            ),
          ),
        ),
        const Spacer(),
        TextButton(
          onPressed: onForgotPassword,
          style: TextButton.styleFrom(
            foregroundColor: SpColors.primary,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            minimumSize: const Size(0, 32),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(
            l10n.forgotPassword,
            style: SpTypography.labelLg.copyWith(
              fontWeight: FontWeight.w700,
              color: SpColors.primary,
            ),
          ),
        ),
      ],
    );
  }
}

class _SignUpFooter extends StatelessWidget {
  const _SignUpFooter();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(
          child: Text(
            l10n.dontHaveAccount,
            style: SpTypography.bodyMd.copyWith(
              color: SpColors.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(width: 4),
        TextButton(
          onPressed: () => context.push(AppRoutes.signUp),
          style: TextButton.styleFrom(
            foregroundColor: SpColors.primary,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            minimumSize: const Size(0, 32),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(
            l10n.signUp,
            style: SpTypography.labelLg.copyWith(
              color: SpColors.primary,
            ),
          ),
        ),
      ],
    );
  }
}
