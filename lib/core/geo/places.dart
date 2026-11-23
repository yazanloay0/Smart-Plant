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
};

/// Best guess for a typed city name; falls back to Nablus.
LatLng centerFor(String city) =>
    kCityCenters[city.trim()] ?? kCityCenters['Nablus']!;

const Distance _distance = Distance();

/// Road distance is roughly 1.3x the straight line in the West Bank hills.
double roadKm(LatLng a, LatLng b) =>
    _distance.as(LengthUnit.Kilometer, a, b) * 1.3;

/// Rough driving time at ~35 km/h average, at least 10 minutes.
int etaMinutes(LatLng a, LatLng b) {
  final m = (roadKm(a, b) / 35 * 60).round();
  return m < 10 ? 10 : m;
}

/// Point [t] (0..1) of the way from [a] to [b].
LatLng lerpLatLng(LatLng a, LatLng b, double t) => LatLng(
      a.latitude + (b.latitude - a.latitude) * t,
      a.longitude + (b.longitude - a.longitude) * t,
    );
