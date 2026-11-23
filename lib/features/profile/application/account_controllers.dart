import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/geo/places.dart';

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
  // TODO(data layer): load and save the signed-in user's profile.
  @override
  UserProfile build() => const UserProfile(
        name: 'Elena Haddad',
        email: 'elena@smartplanet.app',
        phone: '+970 59 123 4567',
        city: 'Nablus',
      );

  void update(UserProfile profile) => state = profile;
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
  int _nextId = 3;

  @override
  AddressBook build() => const AddressBook(
        addresses: [
          Address(
            id: 'a1',
            label: 'Home',
            city: 'Nablus',
            street: 'Rafidia St. 14',
            phone: '+970 59 123 4567',
            location: LatLng(32.2262, 35.2381),
          ),
          Address(
            id: 'a2',
            label: 'Work',
            city: 'Ramallah',
            street: 'Al-Irsal St., Building 3',
            phone: '+970 59 123 4567',
            location: LatLng(31.9073, 35.2069),
          ),
        ],
        defaultId: 'a1',
      );

  Address add({
    required String label,
    required String city,
    required String street,
    required String phone,
    LatLng? location,
  }) {
    final address = Address(
      id: 'a${_nextId++}',
      label: label,
      city: city,
      street: street,
      phone: phone,
      location: location,
    );
    state = AddressBook(
      addresses: [...state.addresses, address],
      defaultId: state.defaultId ?? address.id,
    );
    return address;
  }

  void remove(String id) {
    final rest = [
      for (final a in state.addresses)
        if (a.id != id) a,
    ];
    state = AddressBook(
      addresses: rest,
      defaultId: state.defaultId == id
          ? (rest.isEmpty ? null : rest.first.id)
          : state.defaultId,
    );
  }

  void setDefault(String id) =>
      state = AddressBook(addresses: state.addresses, defaultId: id);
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
  AppSettings build() => const AppSettings();

  void update(AppSettings Function(AppSettings) change) =>
      state = change(state);
}

final settingsProvider =
    NotifierProvider<SettingsController, AppSettings>(SettingsController.new);
