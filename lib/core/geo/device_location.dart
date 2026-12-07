// "Use my location": asks the device where it is. On the web this is the
// browser's location prompt; elsewhere it is not supported yet.
export 'device_location_stub.dart'
    if (dart.library.js_interop) 'device_location_web.dart';
