// "Sign in with Google": opens Google's own sign-in window and returns an
// access token, which the server checks (POST /auth/google). Web only for
// now; elsewhere it throws [GoogleAuthException] with 'google_unsupported'.
export 'google_auth_stub.dart' if (dart.library.js_interop) 'google_auth_web.dart';

class GoogleAuthException implements Exception {
  const GoogleAuthException(this.code);

  /// google_unsupported, google_cancelled, google_failed.
  final String code;

  @override
  String toString() => 'GoogleAuthException($code)';
}
