// Unit tests for the sign-in state machine.
//
// These run WITHOUT widgets: we drive [AuthController] directly through a
// [ProviderContainer] and assert on its published [SignInFormData] states.
// This is the payoff of keeping the screen a "pure reflection" of state -
// every rule from the design (email regex, 8-char password, the idle ->
// submitting -> success -> idle choreography) is checkable in milliseconds.
//
// Run with: flutter test test/auth_controller_test.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:smart_planet/features/auth/application/auth_controller.dart';

void main() {
  group('SignInFormData - validation rules', () {
    test('seeded mock credentials from the Stitch design are valid', () {
      const form = SignInFormData.seeded;

      expect(form.email, 'elena.rossi@botanica.io');
      expect(form.isEmailValid, isTrue);
      expect(form.isPasswordValid, isTrue);
      // The green check badge inside the email field is driven by this:
      expect(form.showEmailCheck, isTrue);
      expect(form.canSubmit, isTrue);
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
          SignInFormData(email: email).isEmailValid,
          isFalse,
          reason: '"$email" should fail the RFC-style check',
        );
      }
    });

    test('requires at least 8 password characters', () {
      expect(const SignInFormData(password: 'Sh0rt!').isPasswordValid, isFalse);
      expect(const SignInFormData(password: 'longenough1').isPasswordValid, isTrue);
    });
  });

  group('AuthController - state machine', () {
    late ProviderContainer container;

    SignInFormData form() => container.read(authControllerProvider);
    AuthController controller() =>
        container.read(authControllerProvider.notifier);

    setUp(() {
      container = ProviderContainer();
    });

    tearDown(() => container.dispose());

    test('starts from the design-seeded state', () {
      expect(form().status, SignInStatus.idle);
      expect(form().obscurePassword, isTrue); // dots, not letters
      expect(form().rememberMe, isTrue); // checkbox pre-ticked in the mock
    });

    test('toggleObscure flips visibility and nothing else', () {
      final before = form();

      controller().toggleObscure();

      expect(form().obscurePassword, !before.obscurePassword);
      expect(form().email, before.email);
      expect(form().status, before.status);
    });

    test('toggleRemember flips the checkbox', () {
      final before = form().rememberMe;

      controller().toggleRemember();

      expect(form().rememberMe, !before);
    });

    test('submit with an invalid email surfaces the email error', () {
      controller().onEmailChanged('broken');

      controller().submit(); // validation branch - returns synchronously

      expect(form().errorMessage, contains('valid email'));
      // Failed validation must NOT start the button choreography:
      expect(form().status, SignInStatus.idle);
    });

    test('submit with a short password surfaces the password error', () {
      controller().onPasswordChanged('tiny');

      controller().submit();

      expect(form().errorMessage, contains('at least 8 characters'));
    });

    test('editing any field clears a previous error message', () {
      controller().onEmailChanged('broken');
      controller().onPasswordChanged('tiny');
      controller().submit();
      expect(form().errorMessage, isNotNull);

      controller().onEmailChanged('elena.rossi@botanica.io');

      expect(form().errorMessage, isNull);
    });

    test(
      'submit runs idle -> submitting -> success -> idle, then clears password',
      () async {
        final List<SignInStatus> phases = <SignInStatus>[];
        container.listen<SignInFormData>(
          authControllerProvider,
          (Object? _, SignInFormData next) {
            if (phases.isEmpty || phases.last != next.status) {
              phases.add(next.status);
            }
          },
        );

        // Real delays: 1.2 s "network" beat + 0.9 s success beat ~ 2.1 s.
        // Well inside the default 30 s per-test timeout.
        await controller().submit();

        expect(phases, <SignInStatus>[
          SignInStatus.submitting,
          SignInStatus.success,
          SignInStatus.idle,
        ]);
        expect(form().password, isEmpty); // wiped after the round trip
        expect(form().email, 'elena.rossi@botanica.io'); // kept for retry UX
      },
    );
  });
}
