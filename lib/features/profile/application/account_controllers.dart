import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/api/api_client.dart';
import '../../../core/geo/places.dart';
import '../../../core/session/session_provider.dart';

// ───────────────────────────── Profile ─────────────────────────────

class UserProfile {
  const UserProfile({
    required this.name,
    required this.email,
    required this.phone,
    required this.city,
  });

  final String name;
  final String email;
  final String phone;
  final String city;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    return parts.take(2).map((p) => p.substring(0, 1)).join().toUpperCase();
  }
}

class ProfileController extends Notifier<UserProfile> {
  @override
  UserProfile build() {
    final s = ref.watch(sessionProvider);
    if (s.token != null) Future.microtask(() => _load(s.token!));
    return UserProfile(
      name: s.signedIn ? s.name : '',
      email: s.email ?? '',
      phone: '',
      city: '',
    );
  }

  Future<void> _load(String token) async {
    try {
      final u = (await apiSend('GET', '/auth/me', token: token)
          as Map<String, dynamic>)['user'] as Map<String, dynamic>;
      state = UserProfile(
        name: u['name'] as String,
        email: u['email'] as String,
        phone: u['phone'] as String? ?? '',
        city: u['city'] as String? ?? '',
      );
    } on ApiException catch (e) {
      debugPrint('Profile: kept the local copy (${e.code}).');
    }
  }

  /// Saves on the server (PATCH /me); returns an error code or null.
  Future<String?> update(UserProfile profile) async {
    final before = state;
    state = profile;
    final token = ref.read(sessionProvider).token;
    if (token == null) return null;
    try {
      await apiSend('PATCH', '/me', token: token, body: {
        'name': profile.name,
        'phone': profile.phone,
        'city': profile.city,
      });
      return null;
    } on ApiException catch (e) {
      state = before;
      return e.code;
    }
  }
}

final profileProvider =
    NotifierProvider<ProfileController, UserProfile>(ProfileController.new);

// ───────────────────────────── Addresses ─────────────────────────────

class Address {
  const Address({
    required this.id,
    required this.label,
    required this.city,
    required this.street,
    required this.phone,
    this.location,
  });

  final String id;
  final String label;
  final String city;
  final String street;
  final String phone;

  /// Pin dropped on the map; null means "somewhere in [city]".
  final LatLng? location;

  /// Where the courier drives to.
  LatLng get point => location ?? centerFor(city);
}

class AddressBook {
  const AddressBook({required this.addresses, required this.defaultId});

  final List<Address> addresses;
  final String? defaultId;

  Address? get defaultAddress {
    for (final a in addresses) {
      if (a.id == defaultId) return a;
    }
    return addresses.isEmpty ? null : addresses.first;
  }
}

class AddressesController extends Notifier<AddressBook> {
  static const _none = AddressBook(addresses: [], defaultId: null);

  String? get _token => ref.read(sessionProvider).token;

  @override
  AddressBook build() {
    ref.listen<Session>(sessionProvider, (prev, next) {
      if (prev?.token != next.token) {
        if (next.token == null) {
          state = _none;
          return;
        }
        load();
      }
    });
    Future.microtask(load);
    return _none;
  }

  Future<void> load() async {
    final token = _token;
    if (token == null) return;
    try {
      _apply(await apiSend('GET', '/addresses', token: token));
    } on ApiException catch (e) {
      debugPrint('Addresses: not loaded (${e.code}).');
    }
  }

  void _apply(Object? rows) {
    final list = [
      for (final r in (rows as List).cast<Map<String, dynamic>>())
        (
          Address(
            id: r['id'] as String,
            label: r['label'] as String,
            city: r['city'] as String,
            street: r['street'] as String,
            phone: r['phone'] as String,
            location: r['lat'] == null || r['lng'] == null
                ? null
                : LatLng(
                    (r['lat'] as num).toDouble(), (r['lng'] as num).toDouble()),
          ),
          r['isDefault'] == true,
        ),
    ];
    state = AddressBook(
      addresses: [for (final a in list) a.$1],
      defaultId:
          list.where((a) => a.$2).firstOrNull?.$1.id ?? list.firstOrNull?.$1.id,
    );
  }

  Future<String?> _save(String method, String path, [Object? body]) async {
    final token = _token;
    if (token == null) return 'no_token';
    try {
      _apply(await apiSend(method, path, token: token, body: body));
      return null;
    } on ApiException catch (e) {
      return e.code;
    }
  }

  Future<String?> add(Address a, {bool makeDefault = false}) =>
      _save('POST', '/addresses', {'isDefault': makeDefault, ..._body(a)});

  /// Edits a saved address (name, city, street, phone, map pin).
  Future<String?> update(Address a) =>
      _save('PATCH', '/addresses/${a.id}', _body(a));

  static Map<String, Object?> _body(Address a) => {
        'label': a.label,
        'city': a.city,
        'street': a.street,
        'phone': a.phone,
        'lat': a.location?.latitude,
        'lng': a.location?.longitude,
      };

  Future<String?> remove(String id) => _save('DELETE', '/addresses/$id');

  Future<String?> setDefault(String id) =>
      _save('PATCH', '/addresses/$id/default');
}

final addressesProvider =
    NotifierProvider<AddressesController, AddressBook>(AddressesController.new);

// ───────────────────────────── Settings ─────────────────────────────

class AppSettings {
  const AppSettings({
    this.wateringReminders = true,
    this.orderUpdates = true,
    this.offers = false,
    this.celsius = true,
  });

  final bool wateringReminders;
  final bool orderUpdates;
  final bool offers;
  final bool celsius;

  AppSettings copyWith({
    bool? wateringReminders,
    bool? orderUpdates,
    bool? offers,
    bool? celsius,
  }) =>
      AppSettings(
        wateringReminders: wateringReminders ?? this.wateringReminders,
        orderUpdates: orderUpdates ?? this.orderUpdates,
        offers: offers ?? this.offers,
        celsius: celsius ?? this.celsius,
      );
}

class SettingsController extends Notifier<AppSettings> {
  @override
  AppSettings build() {
    final token = ref.watch(sessionProvider).token;
    if (token != null) Future.microtask(() => _load(token));
    return const AppSettings();
  }

  Future<void> _load(String token) async {
    try {
      final r = await apiSend('GET', '/me/prefs', token: token)
          as Map<String, dynamic>;
      final m = r['settings'] as Map<String, dynamic>;
      state = AppSettings(
        wateringReminders: m['wateringReminders'] as bool? ?? true,
        orderUpdates: m['orderUpdates'] as bool? ?? true,
        offers: m['offers'] as bool? ?? false,
        celsius: m['celsius'] as bool? ?? true,
      );
    } on ApiException catch (e) {
      debugPrint('Settings: using defaults (${e.code}).');
    }
  }

  void update(AppSettings Function(AppSettings) change) {
    state = change(state);
    final token = ref.read(sessionProvider).token;
    if (token == null) return;
    apiSend('PUT', '/me/prefs', token: token, body: {
      'settings': {
        'wateringReminders': state.wateringReminders,
        'orderUpdates': state.orderUpdates,
        'offers': state.offers,
        'celsius': state.celsius,
      },
    }).catchError((Object e) {
      debugPrint('Settings: not saved ($e).');
      return null;
    });
  }
}

final settingsProvider =
    NotifierProvider<SettingsController, AppSettings>(SettingsController.new);
