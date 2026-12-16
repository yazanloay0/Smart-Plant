import 'api_client.dart';

/// A signed-in account as the server describes it.
class AuthUser {
  const AuthUser({
    required this.id,
    required this.role,
    required this.name,
    required this.email,
    this.nameAr,
    this.phone,
    this.hasPassword = true,
  });

  /// False for an account made with Google that never set a password.
  final bool hasPassword;

  /// Database id (users.id).
  final int id;

  /// 'customer', 'admin', 'expert', 'courier' or 'vendor'.
  final String role;
  final String name;
  final String? nameAr;
  final String email;
  final String? phone;

  factory AuthUser.fromJson(Map<String, dynamic> j) => AuthUser(
        id: (j['id'] as num).toInt(),
        role: j['role'] as String,
        name: j['name'] as String,
        nameAr: j['nameAr'] as String?,
        email: j['email'] as String,
        phone: j['phone'] as String?,
        hasPassword: j['hasPassword'] as bool? ?? true,
      );
}

/// Token + account returned by sign in and sign up.
class AuthResult {
  const AuthResult(this.token, this.user, {this.created = false});

  final String token;
  final AuthUser user;

  /// True when this sign-in just made the account (first Google sign-in).
  final bool created;

  factory AuthResult.fromJson(Map<String, dynamic> j) => AuthResult(
        j['token'] as String,
        AuthUser.fromJson(j['user'] as Map<String, dynamic>),
        created: j['created'] == true,
      );
}

/// Calls to /auth on the backend. All of them throw [ApiException].
abstract final class AuthApi {
  static Future<AuthResult> login(String email, String password) async =>
      AuthResult.fromJson(
        await apiPost('/auth/login', {'email': email, 'password': password}),
      );

  static Future<AuthResult> register(
    String name,
    String email,
    String password,
  ) async =>
      AuthResult.fromJson(await apiPost('/auth/register', {
        'name': name,
        'email': email,
        'password': password,
      }));

  static Future<AuthUser> me(String token) async => AuthUser.fromJson(
        (await apiGet('/auth/me', token: token))['user']
            as Map<String, dynamic>,
      );

  /// Returns the demo code while there is no mail server (null otherwise,
  /// or when no account uses [email]).
  static Future<String?> forgot(String email) async =>
      (await apiPost('/auth/forgot', {'email': email}))['devCode'] as String?;

  /// Changes the signed-in account's password ([current] can be empty for
  /// a Google account with none yet).
  /// Step 1 of changing the password: throws `wrong_password` when
  /// [current] is not the account's password.
  static Future<void> checkPassword(String token, String current) =>
      apiSend('POST', '/auth/check-password',
          token: token, body: {'current': current});

  static Future<void> changePassword(
    String token,
    String current,
    String password,
  ) =>
      apiSend('POST', '/auth/change-password',
          token: token, body: {'current': current, 'password': password});

  /// The Google client id set on the server, or null when Google sign-in
  /// is not set up.
  static Future<String?> googleClientId() async =>
      (await apiGet('/auth/google-config'))['clientId'] as String?;

  static Future<AuthResult> google(String accessToken) async =>
      AuthResult.fromJson(
        await apiPost('/auth/google', {'accessToken': accessToken}),
      );

  static Future<void> verifyCode(String email, String code) =>
      apiPost('/auth/verify-code', {'email': email, 'code': code});

  static Future<void> reset(String email, String code, String password) =>
      apiPost('/auth/reset', {
        'email': email,
        'code': code,
        'password': password,
      });
}
