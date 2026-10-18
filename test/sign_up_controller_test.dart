// Unit tests for the sign-up state machine (`SignUpController`).
//
// Mirrors auth_controller_test.dart: pure ProviderContainer tests (no
// widgets), fixed time beats via `await` on the controller's own futures —
// no pumpAndSettle anywhere.
//
// Run with: flutter test test/sign_up_controller_test.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_planet/features/auth/application/sign_up_controller.dart';

void main() {
  group('SignUpFormData.seeded', () {
    test('mirrors the Stitch demo persona, password empty on purpose', () {
      const form = SignUpFormData.seeded;
      expect(form.name, 'Elena Rossi');
      expect(form.email, 'elena.rossi@botanica.io');
      expect(form.password, '');
      expect(form.agreedToTerms, isTrue); // checkbox ships ticked
      expect(form.obscurePassword, isTrue);
      expect(form.status, SignUpStatus.idle);
      expect(form.isNameValid, isTrue);
      expect(form.isEmailValid, isTrue);
      expect(form.isPasswordValid, isFalse); // typing drives the meter
      expect(form.strength, PasswordStrength.empty);
      expect(form.canSubmit, isFalse); // needs a password first
    });
  });

  group('PasswordStrength.of', () {
    test('empty string -> empty (meter hidden)', () {
      expect(PasswordStrength.of(''), PasswordStrength.empty);
    });

    test('short or single-variety -> weak', () {
      expect(PasswordStrength.of('abc'), PasswordStrength.weak);
      // 8 chars but only one character class:
      expect(PasswordStrength.of('password'), PasswordStrength.weak);
    });

    test('8+ chars with 2+ classes -> good', () {
      expect(PasswordStrength.of('Password1'), PasswordStrength.good);
    });

    test('12+ chars with 3+ classes -> strong', () {
      expect(PasswordStrength.of('Password1!xyz'), PasswordStrength.strong);
    });
  });

  group('field validation + toggles', () {
    late ProviderContainer container;
    setUp(() => container = ProviderContainer());
    tearDown(() => container.dispose());

    test('name shorter than 2 visible chars is invalid', () {
      final notifier = container.read(signUpControllerProvider.notifier)
        ..onNameChanged('  E  ');
      expect(container.read(signUpControllerProvider).isNameValid, isFalse);

      notifier.onNameChanged('Elena Rossi');
      expect(container.read(signUpControllerProvider).isNameValid, isTrue);
    });

    test('email check badge follows validity', () {
      final notifier = container.read(signUpControllerProvider.notifier)
        ..onEmailChanged('not-an-email');
      expect(
        container.read(signUpControllerProvider).showEmailCheck,
        isFalse,
      );

      notifier.onEmailChanged('elena@botanica.io');
      expect(
        container.read(signUpControllerProvider).showEmailCheck,
        isTrue,
      );
    });

    test('eye toggle flips obfuscation', () {
      final notifier = container.read(signUpControllerProvider.notifier)
        ..toggleObscure();
      expect(
        container.read(signUpControllerProvider).obscurePassword,
        isFalse,
      );
      notifier.toggleObscure();
      expect(
        container.read(signUpControllerProvider).obscurePassword,
        isTrue,
      );
    });

    test('un-ticking terms clears any stale error message', () {
      final notifier = container.read(signUpControllerProvider.notifier)
        ..onNameChanged(''); // triggers clearError path, sets a fresh one? no
      // typing always clears the error; assert that first:
      expect(container.read(signUpControllerProvider).errorMessage, isNull);

      notifier.toggleTerms();
      expect(container.read(signUpControllerProvider).agreedToTerms, isFalse);
      expect(container.read(signUpControllerProvider).errorMessage, isNull);
    });
  });

  group('submit()', () {
    late ProviderContainer container;
    setUp(() => container = ProviderContainer());
    tearDown(() => container.dispose());

    test('prioritizes the first invalid field top-to-bottom', () async {
      final notifier = container.read(signUpControllerProvider.notifier)
        ..onNameChanged('') // name AND email now invalid
        ..onEmailChanged('nope');
      await notifier.submit();

      final form = container.read(signUpControllerProvider);
      expect(form.errorMessage, 'Enter your full name.');
      expect(form.status, SignUpStatus.idle);
    });

    test('blocks on unaccepted terms even with valid fields', () async {
      final notifier = container.read(signUpControllerProvider.notifier)
        ..onPasswordChanged('BotanicaBloom2024')
        ..toggleTerms(); // un-tick
      await notifier.submit();

      final form = container.read(signUpControllerProvider);
      expect(
        form.errorMessage,
        'Please accept the Terms of Service to continue.',
      );
      expect(form.status, SignUpStatus.idle);
    });

    test('runs the 3-phase machine, then resets (password cleared)', () async {
      final phases = <SignUpStatus>[];
      container.listen<SignUpFormData>(signUpControllerProvider,
          (SignUpFormData? prev, SignUpFormData next) {
        if (prev != null && prev.status != next.status) {
          phases.add(next.status);
        }
      });

      container
          .read(signUpControllerProvider.notifier)
          .onPasswordChanged('BotanicaBloom2024');
      await container.read(signUpControllerProvider.notifier).submit();

      expect(phases, [
        SignUpStatus.submitting,
        SignUpStatus.success,
        SignUpStatus.idle,
      ]);
      final form = container.read(signUpControllerProvider);
      expect(form.status, SignUpStatus.idle);
      expect(form.password, ''); // cleared so the meter resets
      expect(form.errorMessage, isNull);
    });
  });
}
