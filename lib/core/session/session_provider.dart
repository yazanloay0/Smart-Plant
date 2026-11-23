import 'package:flutter_riverpod/flutter_riverpod.dart';

enum SessionRole { customer, admin, expert, courier, vendor }

/// Who is signed in. Set by the sign-in screen.
class Session {
  const Session({required this.role, required this.name, this.id});

  final SessionRole role;
  final String name;

  /// Account id for staff roles (admin, expert, courier, vendor).
  final String? id;

  String? get expertId => role == SessionRole.expert ? id : null;
  String? get courierId => role == SessionRole.courier ? id : null;
  String? get vendorId => role == SessionRole.vendor ? id : null;
}

const Session _guest =
    Session(role: SessionRole.customer, name: 'Elena Haddad');

class SessionController extends Notifier<Session> {
  // TODO(data layer): restore the session from the stored auth token.
  @override
  Session build() => _guest;

  void signIn(SessionRole role, String name, [String? id]) =>
      state = Session(role: role, name: name, id: id);

  void signInCustomer(String name) => signIn(SessionRole.customer, name);

  void signOut() => state = _guest;
}

final sessionProvider =
    NotifierProvider<SessionController, Session>(SessionController.new);
