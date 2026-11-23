import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/session/accounts.dart';
import '../../delivery/application/couriers_controller.dart';
import '../../experts/application/experts_controller.dart';
import '../../vendors/application/vendors_controller.dart';

/// Phases of the sign-in flow, mirroring the Stitch prototype's script states:
/// idle -> submitting ("Connecting to Greenhouse...") -> success ("Welcome, Elena!").
enum SignInStatus { idle, submitting, success }

/// Immutable form state for the sign-in screen.
///
/// Hand-rolled (no freezed) on purpose - same convention as
/// [OnboardingState] - so the auth module runs without build_runner.
class SignInFormData {
  const SignInFormData({
    this.email = '',
    this.password = '',
    this.rememberMe = true,
    this.obscurePassword = true,
    this.status = SignInStatus.idle,
    this.errorMessage,
  });

  /// Mock seed values lifted 1:1 from the Stitch screen's `value=` attributes
  /// (`elena.rossi@botanica.io` / `BotanicaBloom2024`) so the demo opens in the
  /// exact state the design shows - including the green "valid email" badge.
  static const SignInFormData seeded = SignInFormData(
    email: 'elena.rossi@botanica.io',
    password: 'BotanicaBloom2024',
  );

  final String email;
  final String password;
  final bool rememberMe;
  final bool obscurePassword;
  final SignInStatus status;

  /// Validation feedback shown under the card (design has no error style;
  /// we render the app's `error` token #BA1A1A from the Tailwind palette).
  final String? errorMessage;

  /// Loose RFC-style check - good enough for client-side UX. The server has
  /// the final word (see TODO in [AuthController.submit]).
  bool get isEmailValid =>
      RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$').hasMatch(email);

  /// Design mock uses a 17-char password; require 8+ as a sane minimum.
  bool get isPasswordValid => password.length >= 8;

  /// Whether the green check badge inside the email field is visible.
  bool get showEmailCheck => isEmailValid && status != SignInStatus.submitting;

  bool get canSubmit =>
      isEmailValid && isPasswordValid && status == SignInStatus.idle;

  SignInFormData copyWith({
    String? email,
    String? password,
    bool? rememberMe,
    bool? obscurePassword,
    SignInStatus? status,
    String? errorMessage,
    bool clearError = false,
  }) {
    return SignInFormData(
      email: email ?? this.email,
      password: password ?? this.password,
      rememberMe: rememberMe ?? this.rememberMe,
      obscurePassword: obscurePassword ?? this.obscurePassword,
      status: status ?? this.status,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

/// Application-layer controller for the sign-in screen.
///
/// Owns every piece of mutable state the UI reflects: text values, the
/// password-visibility toggle, remember-me, the button phase machine and
/// validation feedback. The screen stays a pure function of this state -
/// that is what makes the button's idle -> submitting -> success animation
/// deterministic and testable.
class AuthController extends Notifier<SignInFormData> {
  @override
  SignInFormData build() => SignInFormData.seeded;

  StaffAccount? staffAccountFor(String email) => findStaffAccount(
        email: email,
        experts: ref.read(expertsProvider),
        couriers: ref.read(couriersProvider),
        companies: ref.read(companiesProvider),
      );

  void onEmailChanged(String value) =>
      state = state.copyWith(email: value, clearError: true);

  void onPasswordChanged(String value) =>
      state = state.copyWith(password: value, clearError: true);

  /// Eye-icon toggle -> `type="password" | "text"` in the HTML prototype.
  void toggleObscure() =>
      state = state.copyWith(obscurePassword: !state.obscurePassword);

  void updateEmail(String email) => onEmailChanged(email);

  void updatePassword(String password) => onPasswordChanged(password);

  void toggleRemember() {
    state = state.copyWith(
      rememberMe: !state.rememberMe,
    );
  }

  /// Runs the sign-in phase machine.
  ///
  /// The 1.2 s "Connecting to Greenhouse..." and ~0.9 s "Welcome, Elena!"
  /// beats reproduce the prototype's setTimeout choreography. Replace the
  /// delay with the real `POST /api/auth/login` (21-endpoint API surface in
  /// the architecture blueprint) when the data layer lands.
  Future<void> submit() async {
    if (state.status != SignInStatus.idle) return;

    final email = state.email.trim().toLowerCase();
    final password = state.password;

    // Staff accounts (admins, engineer, couriers, companies) have fixed
    // demo passwords; anyone else signs in as a customer.
    final staff = staffAccountFor(email);
    if (staff != null && password != staff.password) {
      state = state.copyWith(errorMessage: 'Incorrect password.');
      return;
    }

    if (!state.isEmailValid) {
      state = state.copyWith(
        errorMessage: 'Please enter a valid email address.',
      );
      return;
    }

    if (!state.isPasswordValid) {
      state = state.copyWith(
        errorMessage: 'Password must be at least 8 characters.',
      );
      return;
    }

    state = state.copyWith(status: SignInStatus.submitting, clearError: true);

    // TODO(data layer): replace with the real auth API call + token storage.
    // `rememberMe` will map to secure persistence vs. session-only storage.
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    state = state.copyWith(status: SignInStatus.success);

    // Give the success state time to register visually; the screen listens
    // for the transition and navigates to /admin or /home during this window.
    await Future<void>.delayed(const Duration(milliseconds: 900));
    state = state.copyWith(status: SignInStatus.idle, password: '');
  }
}

/// camelCase + `Provider` suffix - naming convention enforced by the blueprint.
final authControllerProvider =
    NotifierProvider<AuthController, SignInFormData>(AuthController.new);
