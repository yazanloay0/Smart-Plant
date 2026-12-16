import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

/// The SmartPlant backend (backend/server.js). Change it here when the
/// server moves; on the Android emulator the PC is 10.0.2.2. A phone on
/// the same Wi-Fi uses the PC's LAN IP, so that is the default here.
const String kApiBase = 'https://smart-plant-h9ja.onrender.com';

/// A failed call. [code] is the server's error code ('bad_credentials',
/// 'email_taken', ...) or 'network' when the server could not be reached.
class ApiException implements Exception {
  const ApiException(this.code, [this.message, this.status]);

  final String code;
  final String? message;
  final int? status;

  @override
  String toString() => 'ApiException($code, $status, $message)';
}

Map<String, String> _headers(String? token) => {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };

Future<Map<String, dynamic>> _send(
    Future<http.Response> Function() call) async {
  final http.Response res;
  try {
    res = await call().timeout(const Duration(seconds: 20));
  } on TimeoutException {
    throw const ApiException('network', 'The server took too long to answer.');
  } catch (_) {
    throw const ApiException('network', 'Could not reach the server.');
  }

  Map<String, dynamic> body = const {};
  try {
    final decoded = jsonDecode(utf8.decode(res.bodyBytes));
    if (decoded is Map<String, dynamic>) body = decoded;
  } catch (_) {
    // Not JSON; handled by the status check below.
  }

  if (res.statusCode >= 200 && res.statusCode < 300) return body;
  throw ApiException(
    body['code']?.toString() ?? 'http_${res.statusCode}',
    body['detail']?.toString(),
    res.statusCode,
  );
}

Future<Map<String, dynamic>> apiPost(
  String path,
  Map<String, dynamic> data, {
  String? token,
}) =>
    _send(() => http.post(
          Uri.parse('$kApiBase$path'),
          headers: _headers(token),
          body: jsonEncode(data),
        ));

Future<Map<String, dynamic>> apiGet(String path, {String? token}) => _send(
    () => http.get(Uri.parse('$kApiBase$path'), headers: _headers(token)));

/// Any call: GET, POST, PUT, PATCH or DELETE, with an optional JSON body.
/// Returns the decoded JSON (a Map, a List, or null).
Future<Object?> apiSend(
  String method,
  String path, {
  String? token,
  Object? body,
}) async {
  final http.Response res;
  try {
    final req = http.Request(method, Uri.parse('$kApiBase$path'))
      ..headers.addAll(_headers(token));
    if (body != null) req.body = jsonEncode(body);
    res = await http.Response.fromStream(
      await req.send().timeout(const Duration(seconds: 20)),
    );
  } catch (_) {
    throw const ApiException('network', 'Could not reach the server.');
  }
  Object? decoded;
  try {
    decoded = res.body.isEmpty ? null : jsonDecode(utf8.decode(res.bodyBytes));
  } catch (_) {
    decoded = null;
  }
  if (res.statusCode >= 200 && res.statusCode < 300) return decoded;
  final m = decoded is Map ? decoded : const {};
  throw ApiException(
    m['code']?.toString() ?? 'http_${res.statusCode}',
    m['detail']?.toString(),
    res.statusCode,
  );
}

/// Uploads a photo for any signed-in user; returns '/uploads/...'.
Future<String> apiUploadPhoto(String token, List<int> bytes) async {
  final isPng = bytes.length > 3 && bytes[0] == 0x89 && bytes[1] == 0x50;
  final req = http.MultipartRequest('POST', Uri.parse('$kApiBase/uploads'))
    ..headers['Authorization'] = 'Bearer $token'
    ..files.add(http.MultipartFile.fromBytes(
      'image',
      bytes,
      filename: isPng ? 'photo.png' : 'photo.jpg',
      contentType: MediaType('image', isPng ? 'png' : 'jpeg'),
    ));
  final http.StreamedResponse res;
  try {
    res = await req.send().timeout(const Duration(seconds: 30));
  } catch (_) {
    throw const ApiException('network', 'Could not reach the server.');
  }
  final body = jsonDecode(await res.stream.bytesToString());
  if (res.statusCode != 201) {
    throw ApiException(
        (body is Map ? body['code'] : null)?.toString() ?? 'upload_failed');
  }
  return (body as Map)['path'] as String;
}
