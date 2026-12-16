import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:latlong2/latlong.dart';

/// Why the location could not be read: 'unsupported', 'denied',
/// 'unavailable' or 'timeout'.
class DeviceLocationException implements Exception {
  const DeviceLocationException(this.code);
  final String code;
}

/// navigator.geolocation.getCurrentPosition, as a Future.
Future<LatLng> deviceLocation() {
  final navigator = globalContext['navigator'] as JSObject?;
  final geo = navigator?['geolocation'] as JSObject?;
  if (geo == null) {
    return Future.error(const DeviceLocationException('unsupported'));
  }
  final done = Completer<LatLng>();
  void ok(JSObject pos) {
    final c = pos['coords'] as JSObject;
    final lat = (c['latitude'] as JSNumber).toDartDouble;
    final lng = (c['longitude'] as JSNumber).toDartDouble;
    if (!done.isCompleted) done.complete(LatLng(lat, lng));
  }

  void fail(JSObject err) {
    // 1 = permission denied, 2 = position unavailable, 3 = timeout.
    final code = (err['code'] as JSNumber?)?.toDartInt ?? 2;
    if (!done.isCompleted) {
      done.completeError(DeviceLocationException(
          code == 1 ? 'denied' : code == 3 ? 'timeout' : 'unavailable'));
    }
  }

  final options = JSObject()
    ..['enableHighAccuracy'] = true.toJS
    ..['timeout'] = 15000.toJS
    ..['maximumAge'] = 60000.toJS;
  geo.callMethod<JSAny?>(
      'getCurrentPosition'.toJS, ok.toJS, fail.toJS, options);
  return done.future;
}
