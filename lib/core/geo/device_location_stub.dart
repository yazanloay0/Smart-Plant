import 'package:latlong2/latlong.dart';

/// Why the location could not be read: 'unsupported', 'denied',
/// 'unavailable' or 'timeout'.
class DeviceLocationException implements Exception {
  const DeviceLocationException(this.code);
  final String code;
}

Future<LatLng> deviceLocation() async =>
    throw const DeviceLocationException('unsupported');
