import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../api/api_client.dart';

/// Chat endpoint of backend/server.js (Groq).
const String kAiChatUrl = '$kApiBase/chat';

/// Sends one prompt to the backend and returns the reply text.
/// Throws when the server is down or the reply is empty.
Future<String> askAi(String prompt) async {
  final response = await http
      .post(
        Uri.parse(kAiChatUrl),
        headers: const {'Content-Type': 'application/json'},
        body: jsonEncode({'message': prompt}),
      )
      .timeout(const Duration(seconds: 60));
  if (response.statusCode < 200 || response.statusCode >= 300) {
    throw Exception('HTTP ${response.statusCode}');
  }
  final reply = (jsonDecode(response.body) as Map)['reply']?.toString();
  if (reply == null || reply.trim().isEmpty) throw Exception('empty reply');
  return reply.trim();
}
