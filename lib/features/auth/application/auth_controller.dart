import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

enum SignInStatus {
  idle,
  submitting,
  success,
}

class SignInFormData {
  const SignInFormData({
    this.email = '',
    this.password = '',
    this.status = SignInStatus.idle,
    this.errorMessage,
    this.obscurePassword = true,
    this.rememberMe = true,
  });

  final String email;
  final String password;
  final SignInStatus status;
  final String? errorMessage;
  final bool obscurePassword;
  final bool rememberMe;

  static const seeded = SignInFormData(
    email: 'elena.rossi@botanica.io',
    password: 'BotanicaBloom2024',
    obscurePassword: true,
    rememberMe: true,
  );

  bool get isEmailValid {
    final emailRegex = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$');
    return emailRegex.hasMatch(email.trim());
  }

  bool get isPasswordValid => password.length >= 8;

  bool get isFormValid => isEmailValid && isPasswordValid;

  bool get canSubmit => isFormValid && status != SignInStatus.submitting;

  bool get showEmailCheck => isEmailValid;

  SignInFormData copyWith({
    String? email,
    String? password,
    SignInStatus? status,
    String? errorMessage,
    bool? obscurePassword,
    bool? rememberMe,
    bool clearError = false,
  }) {
    return SignInFormData(
      email: email ?? this.email,
      password: password ?? this.password,
      status: status ?? this.status,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      obscurePassword: obscurePassword ?? this.obscurePassword,
      rememberMe: rememberMe ?? this.rememberMe,
    );
  }
}

class AuthController extends StateNotifier<SignInFormData> {
  AuthController() : super(SignInFormData.seeded);

  static const String adminEmail = 'admin@smartplant.com';
  static const String adminPassword = 'Admin@123';

  void onEmailChanged(String email) {
    state = state.copyWith(
      email: email,
      clearError: true,
    );
  }

  void onPasswordChanged(String password) {
    state = state.copyWith(
      password: password,
      clearError: true,
    );
  }

  // Keep compatibility with the previous controller method names.
  void updateEmail(String email) => onEmailChanged(email);

  void updatePassword(String password) => onPasswordChanged(password);

  void toggleObscure() {
    state = state.copyWith(
      obscurePassword: !state.obscurePassword,
    );
  }

  void toggleRemember() {
    state = state.copyWith(
      rememberMe: !state.rememberMe,
    );
  }

  Future<void> submit() async {
    if (state.status == SignInStatus.submitting) return;

    final email = state.email.trim().toLowerCase();
    final password = state.password;

    // Check the admin password when the admin email is used.
    if (email == adminEmail && password != adminPassword) {
      state = state.copyWith(
        errorMessage: 'Incorrect admin password.',
      );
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

    state = state.copyWith(
      status: SignInStatus.submitting,
      clearError: true,
    );

    await Future<void>.delayed(
      const Duration(milliseconds: 1200),
    );

    state = state.copyWith(
      status: SignInStatus.success,
      clearError: true,
    );

    await Future<void>.delayed(
      const Duration(milliseconds: 900),
    );

    state = state.copyWith(
      status: SignInStatus.idle,
      password: '',
      clearError: true,
    );
  }
}

final authControllerProvider =
    StateNotifierProvider<AuthController, SignInFormData>(
  (ref) => AuthController(),
);
