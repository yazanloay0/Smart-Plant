import 'dart:js_interop';
import 'dart:js_interop_unsafe';

// window.sessionStorage: kept per tab, survives a refresh.
JSObject? get _store {
  try {
    return globalContext['sessionStorage'] as JSObject?;
  } catch (_) {
    return null; // Storage blocked (private mode settings).
  }
}

String? tabRead(String key) {
  final v = _store?.callMethod<JSAny?>('getItem'.toJS, key.toJS);
  return v == null ? null : (v as JSString).toDart;
}

void tabWrite(String key, String value) =>
    _store?.callMethod<JSAny?>('setItem'.toJS, key.toJS, value.toJS);

void tabRemove(String key) =>
    _store?.callMethod<JSAny?>('removeItem'.toJS, key.toJS);
