import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/auth_api.dart';

enum SignUpStatus { idle, submitting, success }

enum PasswordStrength {
  empty(0, ''),
  weak(1, 'Weak'),
  good(2, 'Good'),
  strong(3, 'Strong');

  const PasswordStrength(this.score, this.label);
  final int score;
  final String label;

  static PasswordStrength of(String password) {
    if (password.isEmpty) return PasswordStrength.empty;
    final bool hasLower = password.contains(RegExp(r'[a-z]'));
    final bool hasUpper = password.contains(RegExp(r'[A-Z]'));
    final bool hasDigit = password.contains(RegExp(r'\d'));
    final bool hasSymbol = password.contains(RegExp(r'[^\w\s]'));
    final int variety = [hasLower, hasUpper, hasDigit, hasSymbol]
        .where((bool flag) => flag)
        .length;
    if (password.length >= 12 && variety >= 3) return PasswordStrength.strong;
    if (password.length >= 8 && variety >= 2) return PasswordStrength.good;
    return PasswordStrength.weak;
  }
}

class SignUpFormData {
  const SignUpFormData({
    this.name = '',
    this.email = '',
    this.password = '',
    this.agreedToTerms = false,
    this.obscurePassword = true,
    this.status = SignUpStatus.idle,
    this.errorMessage,
  });

  /// Starts empty: the person types their own details.
  static const SignUpFormData seeded = SignUpFormData();

  final String name;
  final String email;
  final String password;

  /// The Stitch design renders the checkbox already ticked.
  final bool agreedToTerms;

  final bool obscurePassword;
  final SignUpStatus status;

  /// Validation feedback shown under the card - same `error` token as sign-in.
  final String? errorMessage;

  bool get isNameValid => name.trim().length >= 2;

  /// Same loose RFC-style check as sign-in; the server has the final word.
  bool get isEmailValid =>
      RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$').hasMatch(email);

  bool get isPasswordValid => password.length >= 8;

  bool get showEmailCheck => isEmailValid && status != SignUpStatus.submitting;

  PasswordStrength get strength => PasswordStrength.of(password);

  bool get canSubmit =>
      isNameValid &&
      isEmailValid &&
      isPasswordValid &&
      agreedToTerms &&
      status == SignUpStatus.idle;

  SignUpFormData copyWith({
    String? name,
    String? email,
    String? password,
    bool? agreedToTerms,
    bool? obscurePassword,
    SignUpStatus? status,
    String? errorMessage,
    bool clearError = false,
  }) {
    return SignUpFormData(
      name: name ?? this.name,
      email: email ?? this.email,
      password: password ?? this.password,
      agreedToTerms: agreedToTerms ?? this.agreedToTerms,
      obscurePassword: obscurePassword ?? this.obscurePassword,
      status: status ?? this.status,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class SignUpController extends Notifier<SignUpFormData> {
  /// The new account, read by the screen to sign the user in.
  AuthResult? lastResult;

  @override
  SignUpFormData build() => SignUpFormData.seeded;

  void onNameChanged(String value) =>
      state = state.copyWith(name: value, clearError: true);

  void onEmailChanged(String value) =>
      state = state.copyWith(email: value, clearError: true);

  void onPasswordChanged(String value) =>
      state = state.copyWith(password: value, clearError: true);

  void toggleObscure() =>
      state = state.copyWith(obscurePassword: !state.obscurePassword);

  void toggleTerms() =>
      state = state.copyWith(agreedToTerms: !state.agreedToTerms);

  Future<void> submit() async {
    if (state.status != SignUpStatus.idle) return;

    // Error codes; the screen shows them in Arabic or English.
    if (!state.isNameValid || !state.isEmailValid || !state.isPasswordValid) {
      state = state.copyWith(
        errorMessage: switch (true) {
          _ when !state.isNameValid => 'bad_name',
          _ when !state.isEmailValid => 'bad_email',
          _ => 'short_password',
        },
      );
      return;
    }
    if (!state.agreedToTerms) {
      state = state.copyWith(errorMessage: 'terms');
      return;
    }

    state = state.copyWith(status: SignUpStatus.submitting, clearError: true);
    try {
      lastResult = await AuthApi.register(
        state.name.trim(),
        state.email.trim().toLowerCase(),
        state.password,
      );
    } on ApiException catch (e) {
      state = state.copyWith(status: SignUpStatus.idle, errorMessage: e.code);
      return;
    }
    state = state.copyWith(status: SignUpStatus.success);

    await Future<void>.delayed(const Duration(milliseconds: 900));
    state = state.copyWith(status: SignUpStatus.idle, password: '');
  }
}

final signUpControllerProvider =
    NotifierProvider<SignUpController, SignUpFormData>(SignUpController.new);
