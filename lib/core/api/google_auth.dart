export 'google_auth_stub.dart' if (dart.library.js_interop) 'google_auth_web.dart';

class GoogleAuthException implements Exception {
  const GoogleAuthException(this.code);

  /// google_unsupported, google_cancelled, google_failed.
  final String code;

  @override
  String toString() => 'GoogleAuthException($code)';
}
