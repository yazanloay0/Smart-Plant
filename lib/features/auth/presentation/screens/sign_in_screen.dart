import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/sp_language_button.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../application/auth_controller.dart';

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
        context.pushReplacement(
          next.isAdmin ? AppRoutes.admin : AppRoutes.home,
        );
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
    ref.listen<SignInFormData>(authControllerProvider, _onFormChanged);
    final form = ref.watch(authControllerProvider);
    final controller = ref.read(authControllerProvider.notifier);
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
        const SizedBox(height: 12),
        const SizedBox(width: 200, child: _TatreezBand(cell: 2.5)),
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
                    color: _Pal.muted,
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
              leading: const Icon(Icons.apple, size: 24, color: _Pal.ink),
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
                  color: _Pal.red,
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
            activeColor: _Pal.green,
            checkColor: Colors.white,
            side: const BorderSide(color: _Pal.ink, width: 1.5),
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
              style: SpTypography.bodyMd.copyWith(color: _Pal.muted),
            ),
          ),
        ),
        const Spacer(),
        TextButton(
          onPressed: onForgotPassword,
          style: TextButton.styleFrom(
            foregroundColor: _Pal.red,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            minimumSize: const Size(0, 32),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(
            tx.forgotPassword,
            style: SpTypography.labelLg.copyWith(
              fontWeight: FontWeight.w800,
              color: _Pal.red,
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
            style: SpTypography.bodyMd.copyWith(color: _Pal.muted),
          ),
        ),
        const SizedBox(width: 4),
        TextButton(
          onPressed: () => context.push(AppRoutes.signUp),
          style: TextButton.styleFrom(
            foregroundColor: _Pal.red,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            minimumSize: const Size(0, 32),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(
            tx.createAccount,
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
