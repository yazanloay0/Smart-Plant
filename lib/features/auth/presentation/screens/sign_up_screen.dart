import 'package:flutter/gestures.dart';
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
import '../../application/sign_up_controller.dart';
import '../widgets/auth_cta.dart';
import '../widgets/social_button.dart';
import '../widgets/sp_text_field.dart';

<<<<<<< Updated upstream
const Color _kErrorRed = Color(0xFFBA1A1A); // `error` token from the design.

/// `smart_planet_sign_up` - the auth module's registration page (v1.7).
///
/// Built in the same minimal language as the simplified sign-in (v1.6):
/// circle emblem + headline hero, ONE white card holding everything, single
/// footer row. Ported from the Stitch `smart_planet_sign_up` design:
///
///   "Join the green side" headline      -> _HeroSection
///   Continue with Google / Apple pills  -> SocialButton (SVG logos verbatim)
///   "OR" hairline                       -> OrDivider (shared with sign-in)
///   Full Name / Email / Password fields -> SpTextField x3
///   password strength meter             -> _StrengthMeter (Weak/Good/Strong)
///   Terms checkbox w/ inline links      -> _TermsRow (TapGestureRecognizer)
///   "Create Account ->" dark pill       -> AuthCta 3-phase machine
///   "Already have an account? Sign In"  -> _SignInFooter
///
/// All mutable state lives in [signUpControllerProvider]; the widget is a
/// pure reflection of it, and a [ref.listen] block performs the success
/// navigation to /home (same 0.9 s beat contract as sign-in).
=======
>>>>>>> Stashed changes
class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;

  @override
  void initState() {
    super.initState();
    final form = ref.read(signUpControllerProvider);
    _nameController = TextEditingController(text: form.name);
    _emailController = TextEditingController(text: form.email);
    _passwordController = TextEditingController(text: form.password);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// Success beat: the controller holds "Welcome, Elena!" for ~0.9 s, then
  /// this listener replaces the auth stack with the home shell. Remember:
  /// `ref.listen` always hands us a NULLABLE previous state - the first
  /// emission after mount has nothing to compare against yet.
  void _onFormChanged(SignUpFormData? prev, SignUpFormData next) {
    if (prev?.status != SignUpStatus.success &&
        next.status == SignUpStatus.success) {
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
    ref.listen<SignUpFormData>(signUpControllerProvider, _onFormChanged);
    final form = ref.watch(signUpControllerProvider);
    final controller = ref.read(signUpControllerProvider.notifier);

    return Scaffold(
      backgroundColor: SpColors.surface,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
<<<<<<< Updated upstream
              const _HeroSection(),
=======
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
              _HeroSection(l10n: l10n),
>>>>>>> Stashed changes
              const SizedBox(height: 20),
              _SignUpCard(
                form: form,
                controller: controller,
                nameController: _nameController,
                emailController: _emailController,
                passwordController: _passwordController,
                onSocial: _showModuleStub,
                onLegalLink: _showModuleStub,
              ),
              const SizedBox(height: 20),
              const _SignInFooter(),
            ],
          ),
        ),
      ),
    );
  }
}

<<<<<<< Updated upstream
// -----------------------------------------------------------------------------
// Hero: circle emblem + headline + one-line subtitle (Stitch sign-up design)
// -----------------------------------------------------------------------------
=======
>>>>>>> Stashed changes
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
          // Same brand stand-in as sign-in: the mock ships a blank white
          // circle as a logo placeholder; the leaf emblem fills it.
          child: const Icon(
            Icons.local_florist,
            size: 32,
            color: SpColors.primary,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'Join the green side',
          textAlign: TextAlign.center,
          style: SpTypography.headlineLgMobile
              .copyWith(color: SpColors.onSurface),
        ),
        const SizedBox(height: 6),
        Text(
          'Create your Smart Planet account and start growing today.',
          textAlign: TextAlign.center,
          style: SpTypography.bodyMd.copyWith(color: SpColors.onSurfaceVariant),
        ),
      ],
    );
  }
}

<<<<<<< Updated upstream
// -----------------------------------------------------------------------------
// Sign-up card
// -----------------------------------------------------------------------------
=======
>>>>>>> Stashed changes
class _SignUpCard extends StatelessWidget {
  const _SignUpCard({
    required this.form,
    required this.controller,
    required this.nameController,
    required this.emailController,
    required this.passwordController,
    required this.onSocial,
    required this.onLegalLink,
  });

  final SignUpFormData form;
  final SignUpController controller;
  final TextEditingController nameController;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final void Function(String module) onSocial;
  final void Function(String module) onLegalLink;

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
          // Stitch sign-up puts identity providers FIRST, form after.
          SocialButton(
            label: 'Continue with Google',
            svgData: kGoogleLogoSvg,
            onTap: () => onSocial('Google Sign-Up'),
          ),
          const SizedBox(height: 10),
          SocialButton(
            label: 'Continue with Apple',
            svgData: kAppleLogoSvg,
            onTap: () => onSocial('Apple Sign-Up'),
          ),
          const SizedBox(height: 16),
          const OrDivider(caption: 'OR'),
          const SizedBox(height: 16),
          SpTextField(
            label: 'Full Name',
            icon: Icons.person_outline,
            hint: 'Your name',
            controller: nameController,
            textInputAction: TextInputAction.next,
            onChanged: controller.onNameChanged,
          ),
          const SizedBox(height: 16),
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
            hint: 'Create a password (8+ characters)',
            controller: passwordController,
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
          const SizedBox(height: 10),
<<<<<<< Updated upstream
          _StrengthMeter(strength: form.strength),
=======
          _StrengthMeter(
            strength: form.strength,
          ),
>>>>>>> Stashed changes
          const SizedBox(height: 8),
          _TermsRow(
            agreed: form.agreedToTerms,
            onToggle: controller.toggleTerms,
            onLink: onLegalLink,
          ),
          if (form.errorMessage != null)
            Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 8),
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
          const SizedBox(height: 8),
          AuthCta(
            label: 'Create Account',
            submittingLabel: 'Growing your account...',
            successLabel: 'Welcome, Elena!',
            busy: form.status == SignUpStatus.submitting,
            success: form.status == SignUpStatus.success,
            onPressed: () => controller.submit(),
          ),
        ],
      ),
    );
  }
}

<<<<<<< Updated upstream
/// Live password-strength bar: green-family fill over a neutral track, with
/// the verdict label on the right ("Weak" / "Good" / "Strong" - empty while
/// nothing is typed). Scoring lives in [PasswordStrength], the UI just renders.
=======
>>>>>>> Stashed changes
class _StrengthMeter extends StatelessWidget {
  const _StrengthMeter({required this.strength});

  final PasswordStrength strength;

  static const Color _weak = SpColors.outlineVariant;
  static const Color _good = SpColors.primaryContainer;
  static const Color _strong = SpColors.primary;

  @override
  Widget build(BuildContext context) {
    final Color fill = switch (strength) {
      PasswordStrength.weak => _weak,
      PasswordStrength.good => _good,
      PasswordStrength.strong => _strong,
      PasswordStrength.empty => _weak, // width is 0 - color irrelevant
    };
    final double fraction = strength.score / PasswordStrength.strong.score;

    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 4,
            child: Stack(
              children: [
                const DecoratedBox(
                  decoration: BoxDecoration(
                    color: SpColors.surfaceContainerHigh,
                    borderRadius: BorderRadius.all(Radius.circular(2)),
                  ),
                  child: SizedBox.expand(),
                ),
                AnimatedFractionallySizedBox(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOutCubic,
                  widthFactor: fraction,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: fill,
                      borderRadius:
                          const BorderRadius.all(Radius.circular(2)),
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (strength != PasswordStrength.empty) ...[
          const SizedBox(width: 10),
          Text(
            strength.label,
            style: SpTypography.labelSm.copyWith(color: fill),
          ),
        ],
      ],
    );
  }
}

<<<<<<< Updated upstream
/// Terms checkbox with inline legal links. Needs to be STATEFUL only for the
/// [TapGestureRecognizer] lifecycle: recognizers must be disposed, and the
/// cleanest place is a small widget that owns them.
=======
>>>>>>> Stashed changes
class _TermsRow extends StatefulWidget {
  const _TermsRow({
    required this.agreed,
    required this.onToggle,
    required this.onLink,
  });

  final bool agreed;
  final VoidCallback onToggle;
  final void Function(String module) onLink;

  @override
  State<_TermsRow> createState() => _TermsRowState();
}

class _TermsRowState extends State<_TermsRow> {
  late final TapGestureRecognizer _termsRecognizer;
  late final TapGestureRecognizer _privacyRecognizer;

  @override
  void initState() {
    super.initState();
    _termsRecognizer = TapGestureRecognizer()
      ..onTap = () => widget.onLink('Terms of Service');
    _privacyRecognizer = TapGestureRecognizer()
      ..onTap = () => widget.onLink('Privacy Policy');
  }

  @override
  void dispose() {
    _termsRecognizer.dispose();
    _privacyRecognizer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final TextStyle body =
        SpTypography.labelSm.copyWith(color: SpColors.onSurfaceVariant);
    final TextStyle link = SpTypography.labelSm.copyWith(
      color: SpColors.primary,
      fontWeight: FontWeight.w700,
      decoration: TextDecoration.underline,
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 20,
          height: 20,
          child: Checkbox(
            value: widget.agreed,
            onChanged: (_) => widget.onToggle(),
            activeColor: SpColors.primary,
            side: const BorderSide(color: SpColors.outlineVariant, width: 1.5),
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text.rich(
            TextSpan(
              text: 'I agree to the ',
              style: body,
              children: [
                TextSpan(
                  text: 'Terms of Service',
                  style: link,
                  recognizer: _termsRecognizer,
                ),
                const TextSpan(text: ' and '),
                TextSpan(
                  text: 'Privacy Policy',
                  style: link,
                  recognizer: _privacyRecognizer,
                ),
                const TextSpan(text: '.'),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

<<<<<<< Updated upstream
// -----------------------------------------------------------------------------
// Footer
// -----------------------------------------------------------------------------
=======
>>>>>>> Stashed changes
class _SignInFooter extends StatelessWidget {
  const _SignInFooter();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Already have an account?',
          style: SpTypography.bodyMd
              .copyWith(color: SpColors.onSurfaceVariant),
        ),
        const SizedBox(width: 4),
        TextButton(
          onPressed: () => context.push(AppRoutes.signIn),
          style: TextButton.styleFrom(
            foregroundColor: SpColors.primary,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            minimumSize: const Size(0, 32),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(
            'Sign In',
            style: SpTypography.labelLg.copyWith(
              color: SpColors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
