import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Phases of the sign-up flow.
enum SignUpStatus { idle, submitting, success }

/// Password strength model.
///
/// 0 = nothing typed | 1 = Weak | 2 = Good | 3 = Strong.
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

    final int variety = [
      hasLower,
      hasUpper,
      hasDigit,
      hasSymbol,
    ].where((bool flag) => flag).length;

    if (password.length >= 12 && variety >= 3) {
      return PasswordStrength.strong;
    }

    if (password.length >= 8 && variety >= 2) {
      return PasswordStrength.good;
    }

    return PasswordStrength.weak;
  }
}

/// Immutable sign-up form state.
class SignUpFormData {
  const SignUpFormData({
    this.name = '',
    this.email = '',
    this.password = '',
    this.agreedToTerms = true,
    this.obscurePassword = true,
    this.status = SignUpStatus.idle,
    this.errorMessage,
  });

  /// Pre-filled demo persona from the Stitch design.
  static const SignUpFormData seeded = SignUpFormData(
    name: 'Elena Rossi',
    email: 'elena.rossi@botanica.io',
  );

  final String name;
  final String email;
  final String password;
  final bool agreedToTerms;
  final bool obscurePassword;
  final SignUpStatus status;
  final String? errorMessage;

  bool get isNameValid => name.trim().length >= 2;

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

/// Application-layer controller for the sign-up screen.
class SignUpController extends Notifier<SignUpFormData> {
  @override
  SignUpFormData build() => SignUpFormData.seeded;

  void onNameChanged(String value) {
    state = state.copyWith(name: value, clearError: true);
  }

  void onEmailChanged(String value) {
    state = state.copyWith(email: value, clearError: true);
  }

  void onPasswordChanged(String value) {
    state = state.copyWith(password: value, clearError: true);
  }

  void toggleObscure() {
    state = state.copyWith(obscurePassword: !state.obscurePassword);
  }

  void toggleTerms() {
    state = state.copyWith(agreedToTerms: !state.agreedToTerms);
  }

  /// Validates the form and runs the sign-up phases:
  /// idle -> submitting -> success -> idle.
  Future<void> submit() async {
    if (state.status != SignUpStatus.idle) return;

    if (!state.isNameValid || !state.isEmailValid || !state.isPasswordValid) {
      state = state.copyWith(
        errorMessage: switch (true) {
          _ when !state.isNameValid => 'Enter your full name.',
          _ when !state.isEmailValid =>
            'Enter a valid email address, e.g. name@example.com.',
          _ => 'Password must be at least 8 characters.',
        },
      );
      return;
    }

    if (!state.agreedToTerms) {
      state = state.copyWith(
        errorMessage: 'Please accept the Terms of Service to continue.',
      );
      return;
    }

    state = state.copyWith(
      status: SignUpStatus.submitting,
      clearError: true,
    );

    // TODO(data layer): Replace with the real registration API request.
    await Future<void>.delayed(const Duration(milliseconds: 1200));

    state = state.copyWith(status: SignUpStatus.success);

    // Keep the success CTA visible while the screen navigates to /home.
    await Future<void>.delayed(const Duration(milliseconds: 900));

    state = state.copyWith(
      status: SignUpStatus.idle,
      password: '',
    );
  }
}

/// Provider for the sign-up controller.
final signUpControllerProvider =
    NotifierProvider<SignUpController, SignUpFormData>(
  SignUpController.new,
);
