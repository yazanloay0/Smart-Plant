import 'package:latlong2/latlong.dart';

/// SmartPlanet's warehouse, where couriers pick up orders (Nablus,
/// eastern industrial zone).
const LatLng kWarehouse = LatLng(32.2180, 35.2760);

/// City centres used when an address has no pin yet.
const Map<String, LatLng> kCityCenters = {
  'Nablus': LatLng(32.2211, 35.2544),
  'نابلس': LatLng(32.2211, 35.2544),
  'Asira ash-Shamaliya': LatLng(32.2496, 35.2630),
  'عصيرة الشمالية': LatLng(32.2496, 35.2630),
  'Jenin': LatLng(32.4597, 35.2953),
  'جنين': LatLng(32.4597, 35.2953),
  'Tubas': LatLng(32.3209, 35.3699),
  'طوباس': LatLng(32.3209, 35.3699),
  'Tulkarm': LatLng(32.3104, 35.0286),
  'طولكرم': LatLng(32.3104, 35.0286),
  'Qalqilya': LatLng(32.1897, 34.9706),
  'قلقيلية': LatLng(32.1897, 34.9706),
  'Ramallah': LatLng(31.9038, 35.2034),
  'رام الله': LatLng(31.9038, 35.2034),
  'Bethlehem': LatLng(31.7054, 35.2024),
  'بيت لحم': LatLng(31.7054, 35.2024),
  'Hebron': LatLng(31.5326, 35.0998),
  'الخليل': LatLng(31.5326, 35.0998),
  'Salfit': LatLng(32.0838, 35.1806),
  'سلفيت': LatLng(32.0838, 35.1806),
  'Jericho': LatLng(31.8667, 35.4500),
  'أريحا': LatLng(31.8667, 35.4500),
  'Jerusalem': LatLng(31.7784, 35.2350),
  'القدس': LatLng(31.7784, 35.2350),
};

/// The cities above as (English, Arabic) pairs, for pickers. Addresses store
/// the English name; screens show the one for the current language.
final List<(String en, String ar)> kCities = [
  for (var i = 0; i + 1 < kCityCenters.length; i += 2)
    (kCityCenters.keys.elementAt(i), kCityCenters.keys.elementAt(i + 1)),
];

/// A stored city name in the current language ("Nablus" -> "نابلس").
String cityName(String city, {required bool arabic}) {
  for (final (en, ar) in kCities) {
    if (city == en || city == ar) return arabic ? ar : en;
  }
  return city;
}

/// Best guess for a typed city name; falls back to Nablus.
LatLng centerFor(String city) =>
    kCityCenters[city.trim()] ?? kCityCenters['Nablus']!;

const Distance _distance = Distance();

/// The city in [kCities] closest to [point] (English name), e.g. to fill
/// the city when the person uses their device location.
String nearestCity(LatLng point) {
  var best = kCities.first.$1;
  var bestKm = double.infinity;
  for (final (en, _) in kCities) {
    final km = _distance.as(LengthUnit.Kilometer, point, kCityCenters[en]!);
    if (km < bestKm) {
      bestKm = km;
      best = en;
    }
  }
  return best;
}

/// True when [point] is roughly in Palestine (the area the cities cover),
/// so a far-away device location is not used as a delivery pin.
bool nearOurCities(LatLng point) =>
    _distance.as(LengthUnit.Kilometer, point,
        kCityCenters[nearestCity(point)]!) <
    40;

/// Road distance is roughly 1.3x the straight line in the West Bank hills.
double roadKm(LatLng a, LatLng b) =>
    _distance.as(LengthUnit.Kilometer, a, b) * 1.3;
