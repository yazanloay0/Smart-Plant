import 'google_auth.dart';

Future<String> googleAccessToken(String clientId) async =>
    throw const GoogleAuthException('google_unsupported');
