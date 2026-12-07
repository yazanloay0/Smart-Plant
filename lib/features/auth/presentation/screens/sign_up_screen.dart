import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../../core/session/session_provider.dart';
import '../../application/sign_up_controller.dart';
import '../auth_errors.dart';
import '../widgets/auth_brand_panel.dart';
import '../widgets/auth_form_kit.dart';
import '../../../../core/widgets/sp_tatreez.dart';
import '../widgets/google_button.dart';
import '../../application/auth_controller.dart';

/// Maps every text on this screen to the ARB keys that already exist in
/// the project (app_en.arb / app_ar.arb). No new keys are needed.
class _Tx {
  const _Tx(this._l);
  final AppLocalizations _l;

  String get title => _l.joinGreenSide;
  String get subtitle => _l.signUpSubtitle;
  String get fullName => _l.fullName;
  String get fullNameHint => _l.yourName;
  String get emailLabel => _l.emailAddress;
  String get emailHint => _l.emailHint;
  String get passwordLabel => _l.password;
  String get passwordHint => _l.createPasswordHint;
  String get weak => _l.weakPassword;
  String get good => _l.goodPassword;
  String get strong => _l.strongPassword;
  String get agree => _l.agreeToThe;
  String get terms => _l.termsOfService;
  String get and => _l.and;
  String get privacy => _l.privacyPolicy;
  String get createAccount => _l.signUp;
  String get submitting => _l.growingAccount;
  String get success => _l.welcomeElena;
  String get continueGoogle => _l.continueWithGoogle;
  String get orLabel => _l.or;
  String get haveAccount => _l.alreadyHaveAccount;
  String get signIn => _l.signIn;

  String get termsModule => _l.termsModule;
  String get privacyModule => _l.privacyModule;
  String get googleModule => _l.googleSignUpModule;
  String comingSoon(String module) => _l.moduleComingSoon(module);
}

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

  /// Success beat: the controller holds the welcome state for ~0.9 s, then
  /// this listener replaces the auth stack with the home shell.
  void _onFormChanged(SignUpFormData? prev, SignUpFormData next) {
    if (prev?.status != SignUpStatus.success &&
        next.status == SignUpStatus.success) {
      Future<void>.delayed(const Duration(milliseconds: 900), () {
        if (!mounted) return;
        final result = ref.read(signUpControllerProvider.notifier).lastResult;
        if (result == null) return;
        ref.read(sessionProvider.notifier).signInWith(result);
        context.pushReplacement(AppRoutes.home);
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
    ref.listen<SignUpFormData>(signUpControllerProvider, _onFormChanged);
    // "Continue with Google" signs in (or makes the account) the same way
    // as on the sign-in page.
    ref.listen<SignInFormData>(authControllerProvider, (prev, next) {
      if (prev?.status == SignInStatus.success ||
          next.status != SignInStatus.success) {
        return;
      }
      Future<void>.delayed(const Duration(milliseconds: 900), () {
        if (!context.mounted) return;
        final auth = ref.read(authControllerProvider.notifier);
        final result = auth.lastResult;
        if (result == null) return;
        ref.read(sessionProvider.notifier).signInWith(result,
            appId: auth.staffAccountFor(result.user.email)?.id);
        final messenger = ScaffoldMessenger.of(context);
        context.pushReplacement(homeRouteFor(roleFromApi(result.user.role)));
        showGoogleWelcome(messenger, context, result, fromSignUp: true);
      });
    });
    final google = ref.watch(authControllerProvider);
    final form = ref.watch(signUpControllerProvider);
    final controller = ref.read(signUpControllerProvider.notifier);
    final tx = _Tx(AppLocalizations.of(context)!);
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    String t(String en, String a) => ar ? a : en;

    // The farmer planting: a new start.
    const photo = 'assets/images/welcome_2.jpg';

    return AuthPage(
      panel: const AuthBrandPanel(
        photo: photo,
        titleEn: 'Join SmartPlant',
        titleAr: 'أهلاً بك في سمارت بلانت',
        lineEn: 'A free account: your garden, your orders and an engineer '
            'who answers you.',
        lineAr: 'حساب مجاني: حديقتك وطلباتك ومهندس يجيب عن أسئلتك.',
      ),
      compactPanel: const AuthBrandPanel(compact: true, photo: photo),
      children: [
        AuthHeader(
          icon: Icons.person_add_alt_1_rounded,
          title: t('Create an account', 'إنشاء حساب'),
          subtitle:
              t('Free, and it takes a minute', 'مجاني ويستغرق دقيقة واحدة'),
        ),
        AuthField(
          label: tx.fullName,
          icon: Icons.person_outline_rounded,
          hint: tx.fullNameHint,
          controller: _nameController,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.name],
          onChanged: controller.onNameChanged,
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
          obscure: form.obscurePassword,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.newPassword],
          onChanged: controller.onPasswordChanged,
          onSubmitted: (_) => controller.submit(),
          trailing: AuthEyeButton(
            hidden: form.obscurePassword,
            onTap: controller.toggleObscure,
          ),
        ),
        _StrengthMeter(strength: form.strength),
        const SizedBox(height: 10),
        _TermsRow(
          agreed: form.agreedToTerms,
          onToggle: controller.toggleTerms,
          onTerms: () => _showComingSoon(tx.termsModule),
          onPrivacy: () => _showComingSoon(tx.privacyModule),
        ),
        const SizedBox(height: 12),
        AuthError(
          text: form.errorMessage == null
              ? null
              : authErrorText(context, form.errorMessage!),
        ),
        AuthPrimaryButton(
          label: tx.createAccount,
          submittingLabel: tx.submitting,
          successLabel: t('Welcome!', 'أهلاً بك!'),
          busy: form.status == SignUpStatus.submitting,
          success: form.status == SignUpStatus.success,
          onPressed: () => controller.submit(),
        ),
        AuthOrDivider(label: tx.orLabel),
        GoogleSignInButton(
          busy: google.status != SignInStatus.idle,
          onPressed: () =>
              ref.read(authControllerProvider.notifier).signInWithGoogle(),
        ),
        AuthError(
          text: google.errorMessage == null
              ? null
              : authErrorText(context, google.errorMessage!),
        ),
        AuthSwitchLine(
          question: tx.haveAccount,
          action: tx.signIn,
          onTap: () => context.push(AppRoutes.signIn),
        ),
        AuthExtraLinks(
          links: [
            AuthExtraLink(
              key: const Key('signup-browse-as-guest'),
              icon: Icons.explore_outlined,
              label: t('Look around without an account', 'التصفح دون حساب'),
              onTap: () => context.go(AppRoutes.home),
            ),
          ],
        ),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// Password strength: localised label, flag-inspired colours
// -----------------------------------------------------------------------------
class _StrengthMeter extends StatelessWidget {
  const _StrengthMeter({required this.strength});

  final PasswordStrength strength;

  static const Color _good = Color(0xFFB7791F); // olive-oil amber

  @override
  Widget build(BuildContext context) {
    final tx = _Tx(AppLocalizations.of(context)!);

    final Color fill = switch (strength) {
      PasswordStrength.weak => SpPal.red,
      PasswordStrength.good => _good,
      PasswordStrength.strong => SpPal.green,
      PasswordStrength.empty => SpPal.stone,
    };
    final String text = switch (strength) {
      PasswordStrength.weak => tx.weak,
      PasswordStrength.good => tx.good,
      PasswordStrength.strong => tx.strong,
      PasswordStrength.empty => '',
    };
    final double fraction = strength.score / PasswordStrength.strong.score;

    return Row(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: SizedBox(
              height: 6,
              child: Stack(
                children: [
                  const SizedBox.expand(child: ColoredBox(color: SpPal.stone)),
                  AnimatedFractionallySizedBox(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOutCubic,
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: fraction,
                    child: SizedBox.expand(child: ColoredBox(color: fill)),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (strength != PasswordStrength.empty) ...[
          const SizedBox(width: 10),
          Text(
            text,
            style: SpTypography.labelSm.copyWith(
              color: fill,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// Terms row
// -----------------------------------------------------------------------------
class _TermsRow extends StatefulWidget {
  const _TermsRow({
    required this.agreed,
    required this.onToggle,
    required this.onTerms,
    required this.onPrivacy,
  });

  final bool agreed;
  final VoidCallback onToggle;
  final VoidCallback onTerms;
  final VoidCallback onPrivacy;

  @override
  State<_TermsRow> createState() => _TermsRowState();
}

class _TermsRowState extends State<_TermsRow> {
  late final TapGestureRecognizer _termsRecognizer;
  late final TapGestureRecognizer _privacyRecognizer;

  @override
  void initState() {
    super.initState();
    _termsRecognizer = TapGestureRecognizer()..onTap = () => widget.onTerms();
    _privacyRecognizer = TapGestureRecognizer()
      ..onTap = () => widget.onPrivacy();
  }

  @override
  void dispose() {
    _termsRecognizer.dispose();
    _privacyRecognizer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tx = _Tx(AppLocalizations.of(context)!);
    final TextStyle body = SpTypography.labelMd.copyWith(color: SpPal.muted);
    final TextStyle link = SpTypography.labelMd.copyWith(
      color: SpPal.green,
      fontWeight: FontWeight.w800,
      decoration: TextDecoration.underline,
      decorationColor: SpPal.green,
    );

    return AuthCheck(
      value: widget.agreed,
      onTap: widget.onToggle,
      child: Text.rich(
        TextSpan(
          text: tx.agree,
          style: body,
          children: [
            TextSpan(
              text: tx.terms,
              style: link,
              recognizer: _termsRecognizer,
            ),
            TextSpan(text: tx.and),
            TextSpan(
              text: tx.privacy,
              style: link,
              recognizer: _privacyRecognizer,
            ),
          ],
        ),
      ),
    );
  }
}
