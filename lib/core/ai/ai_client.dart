import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../api/api_client.dart';

/// Chat endpoint of backend/server.js (Groq).
const String kAiChatUrl = '$kApiBase/chat';

Future<String> askAi(String prompt, {String? token}) async {
  final response = await http
      .post(
        Uri.parse(kAiChatUrl),
        headers: {
          'Content-Type': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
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
