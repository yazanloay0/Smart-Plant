import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/sp_language_button.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../application/sign_up_controller.dart';

const String _kLogoAsset = 'assets/images/logo_smart_planet.png';

// ───────────────────── Palette + tatreez (self-contained) ─────────────────────

/// Palestinian-inspired palette shared by the auth screens:
/// warm limestone paper, tatreez red, flag/olive green and ink black.
class _Pal {
  static const paper = Color(0xFFF7F1E5);
  static const card = Color(0xFFFFFBF2);
  static const stone = Color(0xFFEDE3CF);
  static const ink = Color(0xFF1F1B16);
  static const red = Color(0xFFA8232B);
  static const green = Color(0xFF2F6B3F);
  static const muted = Color(0xFF6B6254);
}

/// Classic 8-point star motif, stitched as little X's like real tatreez.
const List<String> _kStar = [
  '....#....',
  '..#.#.#..',
  '...###...',
  '.#.###.#.',
  '#########',
  '.#.###.#.',
  '...###...',
  '..#.#.#..',
  '....#....',
];

/// A horizontal tatreez strip. Fills the available width and centres the
/// repeating star pattern (symmetrical, so it looks right in LTR and RTL).
class _TatreezBand extends StatelessWidget {
  const _TatreezBand({super.key, this.cell = 3});

  final double cell;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: cell * (_kStar.length + 2),
      width: double.infinity,
      child: CustomPaint(painter: _TatreezPainter(cell)),
    );
  }
}

class _TatreezPainter extends CustomPainter {
  _TatreezPainter(this.cell);

  final double cell;

  @override
  void paint(Canvas canvas, Size size) {
    const n = 9;
    const gap = 3;
    final unit = (n + gap) * cell;
    final count = ((size.width + gap * cell) / unit).floor();
    if (count < 1) return;
    final total = count * unit - gap * cell;
    final startX = (size.width - total) / 2;
    final top = cell;

    final rail = Paint()
      ..color = _Pal.ink
      ..strokeWidth = 1;
    canvas.drawLine(const Offset(0, 0.5), Offset(size.width, 0.5), rail);
    canvas.drawLine(
      Offset(0, size.height - 0.5),
      Offset(size.width, size.height - 0.5),
      rail,
    );

    void stitch(double x, double y, Color color) {
      final p = Paint()
        ..color = color
        ..strokeWidth = cell * 0.3
        ..strokeCap = StrokeCap.round;
      final i = cell * 0.12;
      canvas.drawLine(
          Offset(x + i, y + i), Offset(x + cell - i, y + cell - i), p);
      canvas.drawLine(
          Offset(x + cell - i, y + i), Offset(x + i, y + cell - i), p);
    }

    for (var k = 0; k < count; k++) {
      final x0 = startX + k * unit;
      final color = k.isEven ? _Pal.red : _Pal.ink;
      for (var r = 0; r < n; r++) {
        for (var c = 0; c < n; c++) {
          if (_kStar[r][c] == '#') {
            stitch(x0 + c * cell, top + r * cell, color);
          }
        }
      }
      if (k < count - 1) {
        stitch(x0 + (n + 1) * cell, top + 4 * cell, _Pal.green);
      }
    }
  }

  @override
  bool shouldRepaint(_TatreezPainter old) => old.cell != cell;
}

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
  String get continueApple => _l.continueWithApple;
  String get orLabel => _l.or;
  String get haveAccount => _l.alreadyHaveAccount;
  String get signIn => _l.signIn;

  String get termsModule => _l.termsModule;
  String get privacyModule => _l.privacyModule;
  String get googleModule => _l.googleSignUpModule;
  String get appleModule => _l.appleSignUpModule;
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
        if (mounted) context.pushReplacement(AppRoutes.home);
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
          backgroundColor: _Pal.ink,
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
    final form = ref.watch(signUpControllerProvider);
    final controller = ref.read(signUpControllerProvider.notifier);
    final tx = _Tx(AppLocalizations.of(context)!);

    return Scaffold(
      backgroundColor: _Pal.paper,
      body: SafeArea(
        child: Column(
          children: [
            // Tatreez strip across the top of the whole page.
            const _TatreezBand(),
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
                      color: _Pal.ink,
                    )
                  else
                    const SizedBox(width: 8),
                  const Spacer(),
                  const SpLanguageButton(),
                ],
              ),
            ),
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
                        _SignUpCard(
                          form: form,
                          controller: controller,
                          nameController: _nameController,
                          emailController: _emailController,
                          passwordController: _passwordController,
                          onGoogle: () => _showComingSoon(tx.googleModule),
                          onApple: () => _showComingSoon(tx.appleModule),
                          onTerms: () => _showComingSoon(tx.termsModule),
                          onPrivacy: () => _showComingSoon(tx.privacyModule),
                        ),
                        const SizedBox(height: 20),
                        const _SignInFooter(),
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
// Hero: logo + headline + subtitle + small tatreez rule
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
              const Icon(Icons.eco, size: 40, color: _Pal.green),
        ),
        const SizedBox(height: 18),
        Text(
          tx.title,
          textAlign: TextAlign.center,
          style: SpTypography.headlineLgMobile.copyWith(
            color: _Pal.ink,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          tx.subtitle,
          textAlign: TextAlign.center,
          style: SpTypography.bodyMd.copyWith(color: _Pal.muted, height: 1.5),
        ),
        const SizedBox(height: 12),
        const SizedBox(width: 200, child: _TatreezBand(cell: 2.5)),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// Sign-up card: double frame, like an embroidered panel
// -----------------------------------------------------------------------------
class _SignUpCard extends StatelessWidget {
  const _SignUpCard({
    required this.form,
    required this.controller,
    required this.nameController,
    required this.emailController,
    required this.passwordController,
    required this.onGoogle,
    required this.onApple,
    required this.onTerms,
    required this.onPrivacy,
  });

  final SignUpFormData form;
  final SignUpController controller;
  final TextEditingController nameController;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final VoidCallback onGoogle;
  final VoidCallback onApple;
  final VoidCallback onTerms;
  final VoidCallback onPrivacy;

  @override
  Widget build(BuildContext context) {
    final tx = _Tx(AppLocalizations.of(context)!);

    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: _Pal.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _Pal.ink, width: 1.5),
      ),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: _Pal.red.withValues(alpha: 0.55),
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Identity providers first, form after.
            _SocialButton(
              label: tx.continueGoogle,
              leading: Text(
                'G',
                style: SpTypography.labelLg.copyWith(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: _Pal.red,
                ),
              ),
              onTap: onGoogle,
            ),
            const SizedBox(height: 10),
            _SocialButton(
              label: tx.continueApple,
              leading: const Icon(Icons.apple, size: 24, color: _Pal.ink),
              onTap: onApple,
            ),
            const SizedBox(height: 16),
            _OrDivider(label: tx.orLabel),
            const SizedBox(height: 16),
            _Field(
              label: tx.fullName,
              icon: Icons.person_outline,
              hint: tx.fullNameHint,
              controller: nameController,
              textInputAction: TextInputAction.next,
              onChanged: controller.onNameChanged,
            ),
            const SizedBox(height: 16),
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
                    color: _Pal.green,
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
                    color: _Pal.muted,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            _StrengthMeter(strength: form.strength),
            const SizedBox(height: 14),
            _TermsRow(
              agreed: form.agreedToTerms,
              onToggle: controller.toggleTerms,
              onTerms: onTerms,
              onPrivacy: onPrivacy,
            ),
            if (form.errorMessage != null)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline, size: 16, color: _Pal.red),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        form.errorMessage!,
                        style: SpTypography.labelSm.copyWith(color: _Pal.red),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 16),
            _PrimaryButton(
              label: tx.createAccount,
              submittingLabel: tx.submitting,
              successLabel: tx.success,
              busy: form.status == SignUpStatus.submitting,
              success: form.status == SignUpStatus.success,
              onPressed: () => controller.submit(),
            ),
          ],
        ),
      ),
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
      PasswordStrength.weak => _Pal.red,
      PasswordStrength.good => _good,
      PasswordStrength.strong => _Pal.green,
      PasswordStrength.empty => _Pal.stone,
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
                  const SizedBox.expand(child: ColoredBox(color: _Pal.stone)),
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
    final TextStyle body = SpTypography.labelSm.copyWith(color: _Pal.muted);
    final TextStyle link = SpTypography.labelSm.copyWith(
      color: _Pal.red,
      fontWeight: FontWeight.w800,
      decoration: TextDecoration.underline,
      decorationColor: _Pal.red,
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
            activeColor: _Pal.green,
            checkColor: Colors.white,
            side: const BorderSide(color: _Pal.ink, width: 1.5),
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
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
        ),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// Footer
// -----------------------------------------------------------------------------
class _SignInFooter extends StatelessWidget {
  const _SignInFooter();

  @override
  Widget build(BuildContext context) {
    final tx = _Tx(AppLocalizations.of(context)!);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(
          child: Text(
            tx.haveAccount,
            style: SpTypography.bodyMd.copyWith(color: _Pal.muted),
          ),
        ),
        const SizedBox(width: 4),
        TextButton(
          onPressed: () => context.push(AppRoutes.signIn),
          style: TextButton.styleFrom(
            foregroundColor: _Pal.red,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            minimumSize: const Size(0, 32),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(
            tx.signIn,
            style: SpTypography.labelLg.copyWith(
              fontWeight: FontWeight.w800,
              color: _Pal.red,
              decoration: TextDecoration.underline,
              decorationColor: _Pal.red,
            ),
          ),
        ),
      ],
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
            color: _Pal.ink,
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
          cursorColor: _Pal.green,
          style: SpTypography.bodyLg.copyWith(color: _Pal.ink),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: SpTypography.bodyMd.copyWith(
              color: _Pal.muted.withValues(alpha: 0.7),
            ),
            prefixIcon: Icon(icon, size: 20, color: _Pal.red),
            suffixIcon: trailing == null
                ? null
                : Padding(
                    padding: const EdgeInsetsDirectional.only(end: 10),
                    child: trailing,
                  ),
            suffixIconConstraints:
                const BoxConstraints(minWidth: 0, minHeight: 0),
            filled: true,
            fillColor: _Pal.paper,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            enabledBorder: _border(_Pal.ink, 1.2),
            focusedBorder: _border(_Pal.green, 2),
            border: _border(_Pal.ink, 1.2),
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
            color: _Pal.ink,
            offset: Offset(isRtl ? -4 : 4, 4),
            blurRadius: 0,
          ),
        ],
      ),
      child: Material(
        color: _Pal.green,
        shape: const RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: _Pal.ink, width: 1.5),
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
      child: Container(height: 1, color: _Pal.ink.withValues(alpha: 0.25)),
    );
    return Row(
      children: [
        line,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            label,
            style: SpTypography.labelMd.copyWith(
              color: _Pal.muted,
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
      color: _Pal.card,
      shape: const RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: _Pal.ink, width: 1.5),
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
                    color: _Pal.ink,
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
