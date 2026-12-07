import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'google_auth.dart';

const _script = 'https://accounts.google.com/gsi/client';
Future<void>? _loading;

/// Adds Google's sign-in script to the page once.
Future<void> _loadScript() => _loading ??= () {
      final done = Completer<void>();
      final document = globalContext['document'] as JSObject;
      final tag = document.callMethod<JSObject>('createElement'.toJS, 'script'.toJS);
      tag['src'] = _script.toJS;
      tag['async'] = true.toJS;
      tag['onload'] = (() => done.complete()).toJS;
      tag['onerror'] = (() {
        _loading = null;
        done.completeError(const GoogleAuthException('google_failed'));
      }).toJS;
      (document['head'] as JSObject).callMethod<JSAny?>('appendChild'.toJS, tag);
      return done.future;
    }();

/// Opens the Google window; completes with the access token.
Future<String> googleAccessToken(String clientId) async {
  await _loadScript();
  final done = Completer<String>();
  final google = globalContext['google'] as JSObject;
  final oauth2 = (google['accounts'] as JSObject)['oauth2'] as JSObject;

  final config = JSObject()
    ..['client_id'] = clientId.toJS
    ..['scope'] = 'openid email profile'.toJS
    ..['callback'] = ((JSObject r) {
      final token = r['access_token'];
      if (token != null && !done.isCompleted) {
        done.complete((token as JSString).toDart);
      } else if (!done.isCompleted) {
        done.completeError(const GoogleAuthException('google_failed'));
      }
    }).toJS
    // Closed the window or refused.
    ..['error_callback'] = ((JSObject e) {
      if (!done.isCompleted) {
        done.completeError(const GoogleAuthException('google_cancelled'));
      }
    }).toJS;

  final client =
      oauth2.callMethod<JSObject>('initTokenClient'.toJS, config);
  client.callMethod<JSAny?>('requestAccessToken'.toJS);
  return done.future.timeout(
    const Duration(minutes: 3),
    onTimeout: () => throw const GoogleAuthException('google_cancelled'),
  );
}
