import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

/// Client for Meshy's image-to-3D API.
///
/// https://docs.meshy.ai/en/api/image-to-3d
class ImageTo3DService {
  ImageTo3DService({required this.apiKey});

  final String apiKey;
  static const String _base = 'https://api.meshy.ai/openapi/v2/image-to-3d';

  Future<String> createTask(File image) async {
    final bytes = await image.readAsBytes();
    final dataUri = 'data:image/jpeg;base64,${base64Encode(bytes)}';
    final response = await http.post(
      Uri.parse(_base),
      headers: <String, String>{
        'Authorization': 'Bearer $apiKey',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(<String, dynamic>{
        'image_url': dataUri,
        'enable_pbr': true,
      }),
    );
    if (response.statusCode != 200 && response.statusCode != 202) {
      throw Exception('Create task failed (${response.statusCode}): ${response.body}');
    }
    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return json['result'] as String;
  }

  Future<Map<String, dynamic>> getTask(String id) async {
    final response = await http.get(
      Uri.parse('$_base/$id'),
      headers: <String, String>{'Authorization': 'Bearer $apiKey'},
    );
    if (response.statusCode != 200) {
      throw Exception('Poll task failed (${response.statusCode}): ${response.body}');
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<File> downloadGlb(String url, String outPath) async {
    final response = await http.get(Uri.parse(url));
    if (response.statusCode != 200) {
      throw Exception('Download failed (${response.statusCode})');
    }
    final file = File(outPath);
    await file.writeAsBytes(response.bodyBytes);
    return file;
  }
}