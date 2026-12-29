import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/auth_api.dart';
import '../../../core/api/google_auth.dart';
import '../../../core/session/accounts.dart';
import '../../delivery/application/couriers_controller.dart';
import '../../experts/application/experts_controller.dart';
import '../../vendors/application/vendors_controller.dart';

enum SignInStatus { idle, submitting, success }

class SignInFormData {
  const SignInFormData({
    this.email = '',
    this.password = '',
    this.rememberMe = true,
    this.obscurePassword = true,
    this.status = SignInStatus.idle,
    this.errorMessage,
  });

  /// Starts empty: the person types their own email and password.
  static const SignInFormData seeded = SignInFormData();

  final String email;
  final String password;
  final bool rememberMe;
  final bool obscurePassword;
  final SignInStatus status;

  final String? errorMessage;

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

class AuthController extends Notifier<SignInFormData> {
  @override
  SignInFormData build() => SignInFormData.seeded;

  String? appIdFor(String email) => staffAppId(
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

  AuthResult? lastResult;

  bool lastWasGoogle = false;

  Future<void> submit() async {
    if (state.status != SignInStatus.idle) return;

    if (!state.isEmailValid) {
      state = state.copyWith(errorMessage: 'bad_email');
      return;
    }
    if (state.password.isEmpty) {
      state = state.copyWith(errorMessage: 'no_password');
      return;
    }

    state = state.copyWith(status: SignInStatus.submitting, clearError: true);
    lastWasGoogle = false;
    try {
      lastResult = await AuthApi.login(
        state.email.trim().toLowerCase(),
        state.password,
      );
    } on ApiException catch (e) {
      state = state.copyWith(status: SignInStatus.idle, errorMessage: e.code);
      return;
    }
    state = state.copyWith(status: SignInStatus.success);

    await Future<void>.delayed(const Duration(milliseconds: 900));
    state = state.copyWith(status: SignInStatus.idle, password: '');
  }

  Future<void> signInWithGoogle() async {
    if (state.status != SignInStatus.idle) return;
    state = state.copyWith(status: SignInStatus.submitting, clearError: true);
    try {
      final clientId = await AuthApi.googleClientId();
      if (clientId == null || clientId.isEmpty) {
        throw const GoogleAuthException('no_google');
      }
      final token = await googleAccessToken(clientId);
      lastResult = await AuthApi.google(token);
      lastWasGoogle = true;
    } on GoogleAuthException catch (e) {
      state = state.copyWith(status: SignInStatus.idle, errorMessage: e.code);
      return;
    } on ApiException catch (e) {
      state = state.copyWith(status: SignInStatus.idle, errorMessage: e.code);
      return;
    }
    state = state.copyWith(status: SignInStatus.success);
    await Future<void>.delayed(const Duration(milliseconds: 900));
    state = state.copyWith(status: SignInStatus.idle, password: '');
  }
}

/// camelCase + `Provider` suffix - naming convention enforced by the blueprint.
final authControllerProvider =
    NotifierProvider<AuthController, SignInFormData>(AuthController.new);
