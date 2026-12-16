import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/auth_api.dart';

// Forgot password, backed by the server:
//   POST /auth/forgot       -> a 6-digit code (hashed in password_resets)
//   POST /auth/verify-code  -> checks it
//   POST /auth/reset        -> saves the new password

enum ResetStep { email, code, newPassword, done }

class ResetState {
  const ResetState({
    this.step = ResetStep.email,
    this.email = '',
    this.code,
    this.verifiedCode,
    this.error,
    this.busy = false,
  });

  final ResetStep step;
  final String email;

  /// The demo code the server returns while there is no mail service.
  /// Null when the server sent none (for example, no account uses the email).
  final String? code;

  /// The code the user typed and the server accepted; sent again with the
  /// new password.
  final String? verifiedCode;

  /// Error code; the screen turns it into text (see auth_errors.dart).
  final String? error;
  final bool busy;

  ResetState copyWith({
    ResetStep? step,
    String? verifiedCode,
    String? error,
    bool clearError = false,
    bool? busy,
  }) =>
      ResetState(
        step: step ?? this.step,
        email: email,
        code: code,
        verifiedCode: verifiedCode ?? this.verifiedCode,
        error: clearError ? null : (error ?? this.error),
        busy: busy ?? this.busy,
      );
}

/// Error codes made on the device (the rest come from the server).
abstract final class ResetError {
  static const badEmail = 'bad_email';
  static const short = 'short_password';
  static const mismatch = 'mismatch';
}

class ResetController extends AutoDisposeNotifier<ResetState> {
  @override
  ResetState build() => const ResetState();

  static bool _validEmail(String e) =>
      RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$').hasMatch(e);

  Future<void> sendCode(String email) async {
    final e = email.trim().toLowerCase();
    if (!_validEmail(e)) {
      state = state.copyWith(error: ResetError.badEmail);
      return;
    }
    state = state.copyWith(busy: true, clearError: true);
    try {
      final code = await AuthApi.forgot(e);
      state = ResetState(step: ResetStep.code, email: e, code: code);
    } on ApiException catch (err) {
      state = state.copyWith(busy: false, error: err.code);
    }
  }

  Future<void> resend() => sendCode(state.email);

  Future<void> checkCode(String entered) async {
    final code = entered.trim();
    state = state.copyWith(busy: true, clearError: true);
    try {
      await AuthApi.verifyCode(state.email, code);
      state = state.copyWith(
        step: ResetStep.newPassword,
        verifiedCode: code,
        busy: false,
      );
    } on ApiException catch (err) {
      state = state.copyWith(busy: false, error: err.code);
    }
  }

  Future<void> savePassword(String password, String confirm) async {
    if (password.length < 8) {
      state = state.copyWith(error: ResetError.short);
      return;
    }
    if (password != confirm) {
      state = state.copyWith(error: ResetError.mismatch);
      return;
    }
    state = state.copyWith(busy: true, clearError: true);
    try {
      await AuthApi.reset(state.email, state.verifiedCode ?? '', password);
      state = state.copyWith(step: ResetStep.done, busy: false);
    } on ApiException catch (err) {
      state = state.copyWith(busy: false, error: err.code);
    }
  }

  void back() {
    final prev = switch (state.step) {
      ResetStep.code => ResetStep.email,
      ResetStep.newPassword => ResetStep.code,
      _ => state.step,
    };
    state = state.copyWith(step: prev, clearError: true);
  }
}

final resetControllerProvider =
    AutoDisposeNotifierProvider<ResetController, ResetState>(
        ResetController.new);
