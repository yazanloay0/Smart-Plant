import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../api/api_client.dart';
import '../api/auth_api.dart';
import '../router/app_router.dart';
import 'tab_store.dart';

enum SessionRole { customer, admin, expert, courier, vendor }

SessionRole roleFromApi(String role) => SessionRole.values.firstWhere(
      (r) => r.name == role,
      orElse: () => SessionRole.customer,
    );

/// The page each role lands on after signing in.
String homeRouteFor(SessionRole role) => switch (role) {
      SessionRole.admin => AppRoutes.admin,
      SessionRole.expert => AppRoutes.expertHome,
      SessionRole.courier => AppRoutes.courierHome,
      SessionRole.vendor => AppRoutes.vendorHome,
      SessionRole.customer => AppRoutes.home,
    };

class Session {
  const Session({
    required this.role,
    required this.name,
    this.id,
    this.userId,
    this.email,
    this.token,
  });

  final SessionRole role;
  final String name;

  final String? id;

  /// Database id (users.id) and login token from the backend.
  final int? userId;
  final String? email;
  final String? token;

  bool get signedIn => token != null;

  String? get expertId => role == SessionRole.expert ? id : null;
  String? get courierId => role == SessionRole.courier ? id : null;
  String? get vendorId => role == SessionRole.vendor ? id : null;
}

/// Nobody signed in yet: a visitor can look around the app as a customer.
const Session _guest = Session(role: SessionRole.customer, name: '');

// Keys on the device ("Remember me").
const _kToken = 'session.token';
const _kRole = 'session.role';
const _kName = 'session.name';
const _kAppId = 'session.appId';
const _kUserId = 'session.userId';
const _kEmail = 'session.email';

// This browser tab's own account (see tab_store.dart).
const _kTab = 'session.tab';

final sessionEndedProvider = StateProvider<String?>((ref) => null);

class SessionController extends Notifier<Session> {
  bool _changingPassword = false;

  @override
  Session build() {
    onSessionEnded = (token, code) {
      if (token != state.token || _changingPassword) return;
      signOut();
      ref.read(sessionEndedProvider.notifier).state = code;
    };
    return _guest;
  }

  Future<void> changePassword(String current, String password) async {
    final s = state;
    final old = s.token;
    if (old == null) throw const ApiException('no_token');
    _changingPassword = true;
    final String token;
    try {
      token = await AuthApi.changePassword(old, current, password);
      state = Session(
        role: s.role,
        name: s.name,
        id: s.id,
        userId: s.userId,
        email: s.email,
        token: token,
      );
    } finally {
      _changingPassword = false;
    }
    _writeTab(state);
    final prefs = await SharedPreferences.getInstance();
    // Only where this account was remembered.
    if (prefs.getString(_kToken) == old) await prefs.setString(_kToken, token);
  }

  void _writeTab(Session s) => tabWrite(
        _kTab,
        jsonEncode({
          'token': s.token,
          'role': s.role.name,
          'name': s.name,
          'userId': s.userId,
          'email': s.email,
          'appId': s.id,
        }),
      );

  Future<void> signInWith(
    AuthResult r, {
    String? appId,
    bool remember = true,
  }) async {
    state = Session(
      role: roleFromApi(r.user.role),
      name: r.user.name,
      id: appId,
      userId: r.user.id,
      email: r.user.email,
      token: r.token,
    );
    _writeTab(state);
    final prefs = await SharedPreferences.getInstance();
    if (!remember) {
      await _forget(prefs);
      return;
    }
    await prefs.setString(_kToken, r.token);
    await prefs.setString(_kRole, r.user.role);
    await prefs.setString(_kName, r.user.name);
    await prefs.setInt(_kUserId, r.user.id);
    await prefs.setString(_kEmail, r.user.email);
    if (appId == null) {
      await prefs.remove(_kAppId);
    } else {
      await prefs.setString(_kAppId, appId);
    }
  }

  Future<bool> restore() async {
    final prefs = await SharedPreferences.getInstance();
    Map<String, dynamic>? tab;
    try {
      final raw = tabRead(_kTab);
      if (raw != null) tab = jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      tab = null;
    }
    final token = tab?['token'] as String? ?? prefs.getString(_kToken);
    if (token == null) return false;

    var role = tab?['role'] as String? ?? prefs.getString(_kRole) ?? 'customer';
    var name = tab?['name'] as String? ?? prefs.getString(_kName) ?? '';
    var email = tab?['email'] as String? ?? prefs.getString(_kEmail);
    var userId = tab?['userId'] as int? ?? prefs.getInt(_kUserId);
    final appId =
        tab != null ? tab['appId'] as String? : prefs.getString(_kAppId);
    try {
      final user = await AuthApi.me(token);
      role = user.role;
      name = user.name;
      email = user.email;
      userId = user.id;
    } on ApiException catch (e) {
      if (e.status == 401) {
        ref.read(sessionEndedProvider.notifier).state = e.code;
        tabRemove(_kTab);
        // The shared one only when it is the same broken token.
        if (prefs.getString(_kToken) == token) await _forget(prefs);
        return false;
      }
    }
    state = Session(
      role: roleFromApi(role),
      name: name,
      id: appId,
      userId: userId,
      email: email,
      token: token,
    );
    return true;
  }

  void signIn(SessionRole role, String name, [String? id]) =>
      state = Session(role: role, name: name, id: id);

  void signInCustomer(String name) => signIn(SessionRole.customer, name);

  void signOut() {
    state = _guest;
    tabRemove(_kTab);
    SharedPreferences.getInstance().then(_forget);
  }

  Future<void> _forget(SharedPreferences prefs) async {
    for (final k in [_kToken, _kRole, _kName, _kAppId, _kUserId, _kEmail]) {
      await prefs.remove(k);
    }
  }
}

final sessionProvider =
    NotifierProvider<SessionController, Session>(SessionController.new);

/// Runs once at start: true when a remembered session was restored.
final sessionRestoreProvider = FutureProvider<bool>(
  (ref) => ref.read(sessionProvider.notifier).restore(),
);
