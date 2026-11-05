import 'package:flutter_riverpod/flutter_riverpod.dart';

<<<<<<< Updated upstream
/// Phases of the sign-up flow - mirrors [SignInStatus] so both auth screens
/// share the same button choreography contract:
/// idle -> submitting ("Growing your account...") -> success ("Welcome, Elena!").
enum SignUpStatus { idle, submitting, success }

/// Password strength model for the meter under the password field.
///
/// 0 = nothing typed | 1 = Weak | 2 = Good | 3 = Strong.
/// The rule set is intentionally simple and explainable - swap it for a real
/// entropy estimator (e.g. zxcvbn) when the data layer lands.
=======
enum SignUpStatus { idle, submitting, success }

>>>>>>> Stashed changes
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

<<<<<<< Updated upstream
/// Immutable form state for the sign-up screen.
///
/// Same hand-rolled (no freezed) convention as [SignInFormData] - the auth
/// module runs without build_runner.
=======
>>>>>>> Stashed changes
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

<<<<<<< Updated upstream
  /// Seed mirrors the Stitch sign-up screen's pre-filled demo persona
  /// ("Elena Rossi"), so the app opens in the exact state the design shows.
  /// The password starts empty on purpose - typing it is what drives the
  /// strength meter.
=======
>>>>>>> Stashed changes
  static const SignUpFormData seeded = SignUpFormData(
    name: 'Elena Rossi',
    email: 'elena.rossi@botanica.io',
  );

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

<<<<<<< Updated upstream
/// Application-layer controller for the sign-up screen.
///
/// Owns every mutable piece the UI reflects; the screen stays a pure function
/// of this state. The 1.2 s + 0.9 s beats reproduce the prototype's
/// setTimeout choreography (identical timing contract to sign-in).
=======
>>>>>>> Stashed changes
class SignUpController extends Notifier<SignUpFormData> {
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

<<<<<<< Updated upstream
  /// Runs the sign-up phase machine. Validation errors are prioritized
  /// top-to-bottom (name -> email -> password -> terms) so the message always
  /// matches the first field the user's eye lands on.
=======
>>>>>>> Stashed changes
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

    state = state.copyWith(status: SignUpStatus.submitting, clearError: true);

    // TODO(data layer): replace with POST /api/auth/register + token storage.
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    state = state.copyWith(status: SignUpStatus.success);

<<<<<<< Updated upstream
    // Success beat: the screen listens for the transition and navigates
    // to /home during this window (same contract as sign-in).
=======
>>>>>>> Stashed changes
    await Future<void>.delayed(const Duration(milliseconds: 900));
    state = state.copyWith(status: SignUpStatus.idle, password: '');
  }
}

<<<<<<< Updated upstream
/// camelCase + `Provider` suffix - naming convention enforced by the blueprint.
=======
>>>>>>> Stashed changes
final signUpControllerProvider =
    NotifierProvider<SignUpController, SignUpFormData>(SignUpController.new);
