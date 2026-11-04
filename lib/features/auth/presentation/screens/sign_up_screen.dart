import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../application/sign_up_controller.dart';
import '../widgets/auth_cta.dart';
import '../widgets/social_button.dart';
import '../widgets/sp_text_field.dart';

const Color _kErrorRed = Color(0xFFBA1A1A);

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

  void _onFormChanged(SignUpFormData? prev, SignUpFormData next) {
    if (prev?.status != SignUpStatus.success &&
        next.status == SignUpStatus.success) {
      Future<void>.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          context.pushReplacement(AppRoutes.home);
        }
      });
    }
  }

  void _showModuleStub(String module) {
    final l10n = AppLocalizations.of(context)!;

    final message = switch (module) {
      'google' => l10n.googleSignUpModule,
      'apple' => l10n.appleSignUpModule,
      'terms' => l10n.termsModule,
      'privacy' => l10n.privacyModule,
      _ => module,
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
    ref.listen<SignUpFormData>(
      signUpControllerProvider,
      _onFormChanged,
    );

    final form = ref.watch(signUpControllerProvider);
    final controller = ref.read(signUpControllerProvider.notifier);

    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: SpColors.surface,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _HeroSection(l10n: l10n),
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

// -----------------------------------------------------------------------------
// Hero Section
// -----------------------------------------------------------------------------

class _HeroSection extends StatelessWidget {
  const _HeroSection({
    required this.l10n,
  });

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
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
          l10n.joinGreenSide,
          textAlign: TextAlign.center,
          style: SpTypography.headlineLgMobile.copyWith(
            color: SpColors.onSurface,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          l10n.signUpSubtitle,
          textAlign: TextAlign.center,
          style: SpTypography.bodyMd.copyWith(
            color: SpColors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// Sign-up Card
// -----------------------------------------------------------------------------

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
          SocialButton(
            label: l10n.continueWithGoogle,
            svgData: kGoogleLogoSvg,
            onTap: () => onSocial('google'),
          ),
          const SizedBox(height: 10),
          SocialButton(
            label: l10n.continueWithApple,
            svgData: kAppleLogoSvg,
            monochromeTint: SpColors.onSurface,
            onTap: () => onSocial('apple'),
          ),
          const SizedBox(height: 16),
          OrDivider(caption: l10n.or),
          const SizedBox(height: 16),

          // Full Name
          SpTextField(
            label: l10n.fullName,
            icon: Icons.person_outline,
            hint: l10n.yourName,
            controller: nameController,
            textInputAction: TextInputAction.next,
            onChanged: controller.onNameChanged,
          ),
          const SizedBox(height: 16),

          // Email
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
                margin: const EdgeInsetsDirectional.only(start: 8),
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

          // Password
          SpTextField(
            label: l10n.password,
            icon: Icons.lock_outlined,
            hint: l10n.createPasswordHint,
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

          _StrengthMeter(
            strength: form.strength,
          ),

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

          const SizedBox(height: 8),

          AuthCta(
            label: l10n.signUp,
            submittingLabel: l10n.growingAccount,
            successLabel: l10n.welcomeElena,
            busy: form.status == SignUpStatus.submitting,
            success: form.status == SignUpStatus.success,
            onPressed: () => controller.submit(),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Password Strength Meter
// -----------------------------------------------------------------------------

class _StrengthMeter extends StatelessWidget {
  const _StrengthMeter({
    required this.strength,
  });

  final PasswordStrength strength;

  static const Color _weak = SpColors.outlineVariant;
  static const Color _good = SpColors.primaryContainer;
  static const Color _strong = SpColors.primary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final Color fill = switch (strength) {
      PasswordStrength.weak => _weak,
      PasswordStrength.good => _good,
      PasswordStrength.strong => _strong,
      PasswordStrength.empty => _weak,
    };

    final double fraction = strength.score / PasswordStrength.strong.score;

    final String strengthLabel = switch (strength) {
      PasswordStrength.weak => l10n.weakPassword,
      PasswordStrength.good => l10n.goodPassword,
      PasswordStrength.strong => l10n.strongPassword,
      PasswordStrength.empty => '',
    };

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
                    borderRadius: BorderRadius.all(
                      Radius.circular(2),
                    ),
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
                      borderRadius: const BorderRadius.all(
                        Radius.circular(2),
                      ),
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
            strengthLabel,
            style: SpTypography.labelSm.copyWith(
              color: fill,
            ),
          ),
        ],
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// Terms and Conditions
// -----------------------------------------------------------------------------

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
      ..onTap = () => widget.onLink('terms');

    _privacyRecognizer = TapGestureRecognizer()
      ..onTap = () => widget.onLink('privacy');
  }

  @override
  void dispose() {
    _termsRecognizer.dispose();
    _privacyRecognizer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final TextStyle body = SpTypography.labelSm.copyWith(
      color: SpColors.onSurfaceVariant,
    );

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
            side: const BorderSide(
              color: SpColors.outlineVariant,
              width: 1.5,
            ),
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text.rich(
            TextSpan(
              text: l10n.agreeToThe,
              style: body,
              children: [
                TextSpan(
                  text: l10n.termsOfService,
                  style: link,
                  recognizer: _termsRecognizer,
                ),
                TextSpan(
                  text: l10n.and,
                  style: body,
                ),
                TextSpan(
                  text: l10n.privacyPolicy,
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

// -----------------------------------------------------------------------------
// Sign-in Footer
// -----------------------------------------------------------------------------

class _SignInFooter extends StatelessWidget {
  const _SignInFooter();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          l10n.alreadyHaveAccount,
          style: SpTypography.bodyMd.copyWith(
            color: SpColors.onSurfaceVariant,
          ),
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
            l10n.signIn,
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
