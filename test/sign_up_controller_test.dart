/// Unit tests for [SignUpController] / [SignUpFormData] - pure application
/// layer, no widgets, no pumpAsync. The submit phase machine runs inside a
/// [FakeAsync] zone so the 1.2 s + 0.9 s beats elapse instantly.
import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:smart_planet/features/auth/application/sign_up_controller.dart';

void main() {
  ProviderContainer containerOf() {
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);
    return container;
  }

  group('SignUpFormData seeded persona', () {
    test('matches the Stitch demo state: valid identity, empty password',
        () {
      const SignUpFormData form = SignUpFormData.seeded;

      expect(form.name, 'Elena Rossi');
      expect(form.email, 'elena.rossi@botanica.io');
      expect(form.password, isEmpty);
      expect(form.agreedToTerms, isTrue,
          reason: 'the mock renders the terms checkbox already ticked');
      expect(form.obscurePassword, isTrue);
      expect(form.status, SignUpStatus.idle);
      expect(form.isNameValid, isTrue);
      expect(form.isEmailValid, isTrue);
      expect(form.isPasswordValid, isFalse,
          reason: 'the password starts empty so the meter can be driven');
      expect(form.canSubmit, isFalse,
          reason: 'password gate keeps the CTA disabled on first paint');
    });

    test('email validator accepts the seeded address, rejects malformed ones',
        () {
      const SignUpFormData base = SignUpFormData.seeded;

      expect(base.isEmailValid, isTrue);

      const List<String> bad = <String>[
        '',
        'elena',
        'elena@botanica',
        'elena.botanica.io',
        'elena @botanica.io',
        '@botanica.io',
      ];
      for (final String email in bad) {
        expect(base.copyWith(email: email).isEmailValid, isFalse,
            reason: '$email should fail the RFC-style check');
      }
    });
  });

  group('PasswordStrength.of ladder', () {
    test('climbs empty -> weak -> good -> strong with matching meter copy',
        () {
      expect(PasswordStrength.of(''), PasswordStrength.empty);
      expect(PasswordStrength.of('').score, 0);

      expect(PasswordStrength.of('abc'), PasswordStrength.weak,
          reason: 'short, single variety');
      expect(PasswordStrength.of('abcdefg1'), PasswordStrength.good,
          reason: '8 chars, letters + digit');
      expect(PasswordStrength.of('Abcdefg1'), PasswordStrength.good,
          reason: 'still good: 8 chars, 2 varieties');
      expect(PasswordStrength.of('Abcdefgh123!x'), PasswordStrength.strong,
          reason: '12+ chars, 3+ varieties');

      // The labels feed the meter under the password field verbatim.
      expect(PasswordStrength.weak.score, 1);
      expect(PasswordStrength.weak.label, 'Weak');
      expect(PasswordStrength.good.score, 2);
      expect(PasswordStrength.good.label, 'Good');
      expect(PasswordStrength.strong.score, 3);
      expect(PasswordStrength.strong.label, 'Strong');
    });
  });

  group('canSubmit gates', () {
    test('opens only when name, email, password and terms are all valid',
        () {
      final SignUpFormData valid =
          SignUpFormData.seeded.copyWith(password: 'PlantMom42!');

      expect(valid.canSubmit, isTrue);

      // Name too short.
      expect(valid.copyWith(name: '  ').canSubmit, isFalse);
      // Email malformed.
      expect(valid.copyWith(email: 'not-an-email').canSubmit, isFalse);
      // Password under 8 chars.
      expect(valid.copyWith(password: 'abc1!').canSubmit, isFalse);
      // Terms unticked.
      expect(valid.copyWith(agreedToTerms: false).canSubmit, isFalse);
    });
  });

  group('submit validation errors', () {
    test('empty password reports the password error and stays idle',
        () async {
      final ProviderContainer container = containerOf();

      await container.read(signUpControllerProvider.notifier).submit();

      final SignUpFormData state = container.read(signUpControllerProvider);
      expect(state.errorMessage,
          'Password must be at least 8 characters.');
      expect(state.status, SignUpStatus.idle);
      expect(state.password, isEmpty);
    });

    test('blank name reports the name error first (top-to-bottom priority)',
        () async {
      final ProviderContainer container = containerOf();
      // Invalidate BOTH top fields: if priority were wrong (e.g. email
      // checked first), the message would leak the email copy instead.
      container.read(signUpControllerProvider.notifier).onNameChanged('   ');
      container
          .read(signUpControllerProvider.notifier)
          .onEmailChanged('not-an-email');

      await container.read(signUpControllerProvider.notifier).submit();

      expect(container.read(signUpControllerProvider).errorMessage,
          'Enter your full name.');
    });

    test('unticked terms reports the terms error even with a strong password',
        () async {
      final ProviderContainer container = containerOf();
      final SignUpController controller =
          container.read(signUpControllerProvider.notifier);
      controller.onPasswordChanged('PlantMom42!');
      controller.toggleTerms();

      await controller.submit();

      expect(container.read(signUpControllerProvider).errorMessage,
          'Please accept the Terms of Service to continue.');
      expect(container.read(signUpControllerProvider).status,
          SignUpStatus.idle);
    });
  });

  group('submit phase machine', () {
    test('idle -> submitting -> success -> idle, then the password is cleared',
        () {
      FakeAsync().run((FakeAsync async) {
        final ProviderContainer container = ProviderContainer();
        addTearDown(container.dispose);
        final SignUpController controller =
            container.read(signUpControllerProvider.notifier);
        controller.onPasswordChanged('PlantMom42!');

        // Unawaited on purpose: the phase machine's timers are faked and
        // drained by flushTimers() at the end of this test.
        // ignore: unawaited_futures
        controller.submit();

        // Phase 1: entering "submitting" happens synchronously, before the
        // first await - the CTA flips on the same frame as the tap.
        expect(container.read(signUpControllerProvider).status,
            SignUpStatus.submitting);
        expect(container.read(signUpControllerProvider).errorMessage, isNull);

        // Phase 2: after the 1200 ms "Growing your account..." beat.
        async.elapse(const Duration(milliseconds: 1200));
        expect(container.read(signUpControllerProvider).status,
            SignUpStatus.success);

        // Guard: a second submit during the success window is a no-op.
        controller.submit();
        expect(container.read(signUpControllerProvider).status,
            SignUpStatus.success);

        // Phase 3: after the 900 ms "Welcome, Elena!" beat the machine resets
        // and the password field is wiped (back to a fresh persona).
        async.elapse(const Duration(milliseconds: 900));
        expect(container.read(signUpControllerProvider).status,
            SignUpStatus.idle);
        expect(container.read(signUpControllerProvider).password, isEmpty);

        // Drain any remaining fake timers; a failure inside the phase
        // machine would surface here.
        async.flushTimers();
      });
    });
  });
}
