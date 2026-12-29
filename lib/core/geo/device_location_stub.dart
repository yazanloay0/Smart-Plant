import 'package:latlong2/latlong.dart';

class DeviceLocationException implements Exception {
  const DeviceLocationException(this.code);
  final String code;
}

Future<LatLng> deviceLocation() async =>
    throw const DeviceLocationException('unsupported');
