import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
<<<<<<< Updated upstream
=======
import '../../../../core/widgets/sp_language_button.dart';
import '../../../../l10n/generated/app_localizations.dart';
>>>>>>> Stashed changes
import '../../application/auth_controller.dart';
import '../widgets/auth_cta.dart';
import '../widgets/social_button.dart';
import '../widgets/sp_text_field.dart';

<<<<<<< Updated upstream
const Color _kErrorRed = Color(0xFFBA1A1A); // `error` token from the design.

/// `smart_planet_sign_in` - the auth module's login page, simplified in v1.6
/// to the user's minimal Figma mock:
///
///   white circle logo placeholder      -> _HeroSection emblem
///   "Let's Get Started!" headline      -> _HeroSection
///   white card: email / password /     -> _SignInCard
///   remember + forgot / CTA / socials
///   "Don't have an account? Sign up"   -> _SignUpFooter
///
/// Retired vs v1.3-v1.5: WelcomeHeader bar, ambient glow orbs, spark badge,
/// "Botanical Telemetry" chip + pulsing dot, subtitle paragraph, SSL
/// assurance strip. All mutable state still lives in [authControllerProvider];
/// the widget is a pure reflection of it, and a [ref.listen] block performs
/// the success navigation.
=======
>>>>>>> Stashed changes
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

  /// Success beat: the controller holds "Welcome, Elena!" for ~0.9 s, then
  /// this listener replaces the auth stack with the home shell.
  /// `ref.listen` always hands us a NULLABLE previous state - the first
  /// emission after mount has nothing to compare against yet. That is why
  /// [prev] is `SignInFormData?` while [next] never is.
  void _onFormChanged(SignInFormData? prev, SignInFormData next) {
    if (prev?.status != SignInStatus.success &&
        next.status == SignInStatus.success) {
      Future<void>.delayed(const Duration(milliseconds: 900), () {
        if (mounted) context.pushReplacement(AppRoutes.home);
      });
    }
  }

  void _showModuleStub(String module) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: SpColors.onSurface,
          content: Text(
            '$module ships with its own feature module.',
            style: SpTypography.bodyMd
                .copyWith(color: SpColors.surfaceContainerLowest),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<SignInFormData>(authControllerProvider, _onFormChanged);
    final form = ref.watch(authControllerProvider);
    final controller = ref.read(authControllerProvider.notifier);

    return Scaffold(
      backgroundColor: SpColors.surface,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  if (context.canPop())
                    IconButton(
                      onPressed: () => context.pop(),
                      icon: const Icon(Icons.arrow_back),
                      color: SpColors.onSurface,
                    ),
                  const Spacer(),
                  const SpLanguageButton(),
                ],
              ),
              const SizedBox(height: 8),
              const _HeroSection(),
              const SizedBox(height: 20),
              _SignInCard(
                form: form,
                controller: controller,
                emailController: _emailController,
                passwordController: _passwordController,
                passwordFocus: _passwordFocus,
                onForgotPassword: () => _showModuleStub('Forgot Password'),
                onApple: () => _showModuleStub('Apple Sign-In'),
                onGoogle: () => _showModuleStub('Google Sign-In'),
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

// -----------------------------------------------------------------------------
// Hero: white circle logo placeholder + headline (mock v1.6)
// -----------------------------------------------------------------------------
class _HeroSection extends StatelessWidget {
  const _HeroSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: SpColors.primaryFixed,
            border: Border.all(color: SpColors.hairline),
          ),
          // The mock ships a blank white circle as a logo placeholder; the
          // brand leaf stands in until the real mark is exported.
          child: const Icon(
            Icons.local_florist,
            size: 32,
            color: SpColors.primary,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          "Let's Get Started!",
          textAlign: TextAlign.center,
          style: SpTypography.headlineLgMobile
              .copyWith(color: SpColors.onSurface),
        ),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// Sign-in card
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
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: SpColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: SpColors.hairline),
        boxShadow: const [
          BoxShadow(
            color: SpColors.softShadow,
            offset: Offset(0, 8),
            blurRadius: 24,
            spreadRadius: -8,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SpTextField(
            label: 'Email Address',
            icon: Icons.mail_outlined,
            hint: 'name@example.com',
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
            label: 'Password',
            icon: Icons.lock_outlined,
            hint: 'Enter your password',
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
<<<<<<< Updated upstream
                  const Icon(Icons.error_outline,
                      size: 14, color: _kErrorRed),
=======
                  const Icon(
                    Icons.error_outline,
                    size: 14,
                    color: SpColors.danger,
                  ),
>>>>>>> Stashed changes
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      form.errorMessage!,
<<<<<<< Updated upstream
                      style: SpTypography.labelSm
                          .copyWith(color: _kErrorRed),
=======
                      style: SpTypography.labelSm.copyWith(
                        color: SpColors.danger,
                      ),
>>>>>>> Stashed changes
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
            label: 'Sign In',
            submittingLabel: 'Connecting to Greenhouse...',
            successLabel: 'Welcome, Elena!',
            busy: form.status == SignInStatus.submitting,
            success: form.status == SignInStatus.success,
            onPressed: () => controller.submit(),
          ),
          const SizedBox(height: 16),
          const OrDivider(),
          const SizedBox(height: 10),
          SocialButton(
            label: 'Continue with Apple',
            svgData: kAppleLogoSvg,
<<<<<<< Updated upstream
=======
            monochromeTint: SpColors.onSurface,
>>>>>>> Stashed changes
            onTap: onApple,
          ),
          const SizedBox(height: 10),
          SocialButton(
            label: 'Continue with Google',
            svgData: kGoogleLogoSvg,
            onTap: onGoogle,
          ),
        ],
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
    return Row(
      children: [
        SizedBox(
          width: 20,
          height: 20,
          child: Checkbox(
            value: rememberMe,
            onChanged: (_) => onRememberChanged(),
            activeColor: SpColors.primary,
            side: const BorderSide(color: SpColors.outlineVariant, width: 1.5),
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: onRememberChanged,
          behavior: HitTestBehavior.opaque,
          child: Text(
            'Remember me',
            style: SpTypography.bodyMd
                .copyWith(color: SpColors.onSurfaceVariant),
          ),
        ),
        const Spacer(),
        TextButton(
          onPressed: onForgotPassword,
          style: TextButton.styleFrom(
            // Mock v1.6 renders the link in the brand green (same hue as the
            // "Sign up" footer link), bold, next to the dark "Remember me".
            foregroundColor: SpColors.primary,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            minimumSize: const Size(0, 32),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(
            'Forgot Password?',
            style: SpTypography.labelLg
                .copyWith(fontWeight: FontWeight.w700, color: SpColors.primary),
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
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          "Don't have an account?",
          style: SpTypography.bodyMd
              .copyWith(color: SpColors.onSurfaceVariant),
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
            'Sign up',
            style: SpTypography.labelLg.copyWith(color: SpColors.primary),
          ),
        ),
      ],
    );
  }
}
