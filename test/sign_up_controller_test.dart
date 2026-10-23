// Unit tests for the sign-up state machine (backfilled in v1.8 - the v1.7
// release notes promised this coverage; these tests make it real).
//
// Same harness as auth_controller_test.dart: no widgets, we drive
// [SignUpController] through a [ProviderContainer] and assert on the
// published [SignUpFormData]. Every design rule is checkable in milliseconds:
// name/email/password validation, the Weak/Good/Strong meter rules, the terms
// gate, and the idle -> submitting -> success -> idle choreography.
//
// Run with: flutter test test/sign_up_controller_test.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:smart_planet/features/auth/application/sign_up_controller.dart';

void main() {
  group('SignUpFormData - validation & strength rules', () {
    test('seeded persona is valid except the password (meter starts empty)',
        () {
      const form = SignUpFormData.seeded;

      expect(form.name, 'Elena Rossi');
      expect(form.email, 'elena.rossi@botanica.io');
      expect(form.isNameValid, isTrue);
      expect(form.isEmailValid, isTrue);
      // The green check badge inside the email field is driven by this:
      expect(form.showEmailCheck, isTrue);
      // But the password is intentionally empty - typing it drives the meter.
      expect(form.isPasswordValid, isFalse);
      expect(form.strength, PasswordStrength.empty);
      expect(form.canSubmit, isFalse);
    });

    test('rejects malformed emails', () {
      const bad = <String>[
        'plainaddress',
        'a@b', // no TLD
        'a@b.', // empty TLD
        '@x.com', // missing local part
        'a b@c.com', // space
      ];

      for (final email in bad) {
        expect(
          SignUpFormData(email: email).isEmailValid,
          isFalse,
          reason: '"$email" should fail the RFC-style check',
        );
      }
    });

    test('strength ladder: empty -> weak -> good -> strong', () {
      expect(PasswordStrength.of(''), PasswordStrength.empty);
      // Too short, even with 2+ char varieties:
      expect(PasswordStrength.of('abc1'), PasswordStrength.weak);
      // 8 chars, 3 varieties:
      expect(PasswordStrength.of('Abcdefg1'), PasswordStrength.good);
      // 12+ chars, all 4 varieties:
      expect(PasswordStrength.of('Abcdefgh123!@'), PasswordStrength.strong);
    });

    test('canSubmit requires name, email, password AND the terms tick', () {
      SignUpFormData form() => const SignUpFormData(
            name: 'Elena Rossi',
            email: 'elena.rossi@botanica.io',
            password: 'Planthappy1',
          );

      expect(form().canSubmit, isTrue); // all four gates open
      expect(
        form()
            .copyWith(name: 'E')
            .canSubmit,
        isFalse, // name shorter than 2 chars
      );
      expect(
        form().copyWith(agreedToTerms: false).canSubmit,
        isFalse, // terms unchecked
      );
    });
  });

  group('SignUpController - state machine', () {
    late ProviderContainer container;

    SignUpFormData form() => container.read(signUpControllerProvider);
    SignUpController controller() =>
        container.read(signUpControllerProvider.notifier);

    setUp(() {
      container = ProviderContainer();
    });

    tearDown(() => container.dispose());

    test('starts from the design-seeded state', () {
      expect(form().status, SignUpStatus.idle);
      expect(form().obscurePassword, isTrue); // dots, not letters
      expect(form().agreedToTerms, isTrue); // checkbox pre-ticked in the design
    });

    test('submit with an empty password surfaces the password error', () {
      controller().submit(); // seeded persona: name+email valid, password empty

      expect(form().errorMessage, contains('at least 8 characters'));
      // Failed validation must NOT start the button choreography:
      expect(form().status, SignUpStatus.idle);
    });

    test('unchecking the terms blocks submit with the terms error', () {
      controller().onPasswordChanged('Planthappy1'); // pass the password gate
      controller().toggleTerms();

      controller().submit();

      expect(form().errorMessage, contains('Terms of Service'));
      expect(form().status, SignUpStatus.idle);
    });

    test(
      'valid submit runs idle -> submitting -> success -> idle, clears password',
      () async {
        controller().onPasswordChanged('Planthappy1'); // make the form valid

        final List<SignUpStatus> phases = <SignUpStatus>[];
        container.listen<SignUpFormData>(
          signUpControllerProvider,
          (Object? _, SignUpFormData next) {
            if (phases.isEmpty || phases.last != next.status) {
              phases.add(next.status);
            }
          },
        );

        // Real delays: 1.2 s "network" beat + 0.9 s success beat ~ 2.1 s.
        // Well inside the default 30 s per-test timeout.
        await controller().submit();

        expect(phases, <SignUpStatus>[
          SignUpStatus.submitting,
          SignUpStatus.success,
          SignUpStatus.idle,
        ]);
        expect(form().password, isEmpty); // wiped after the round trip
        expect(form().email, 'elena.rossi@botanica.io'); // kept for retry UX
      },
    );
  });
}
