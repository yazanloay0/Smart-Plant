import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

/// Client for Neural4D's image-to-3D API.
/// https://docs.neural4d.com
class ImageTo3DService {
  ImageTo3DService({required this.token});

  final String token;
  static const String _genUrl =
      'https://alb.neural4d.com:3000/api/generateModelWithImage';
  static const String _retrieveUrl =
      'https://alb.neural4d.com:3000/api/retrieveModel';

  Future<String> createTask(Uint8List bytes, String filename) async {
    final request = http.MultipartRequest('POST', Uri.parse(_genUrl));
    request.headers['Authorization'] = 'Bearer $token';
    request.files
        .add(http.MultipartFile.fromBytes('image', bytes, filename: filename));
    request.fields['modelCount'] = '1';
    request.fields['disablePbr'] = '0';
    request.fields['onlyGenerateMesh'] = 'false';
    request.fields['mesh_quality'] = 'high';
    request.fields['faceNum'] = '1000000';

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);
    if (response.statusCode != 200) {
      throw Exception(
          'Generate failed (${response.statusCode}): ${response.body}');
    }
    final json = jsonDecode(response.body) as Map<String, dynamic>;
    if (json.containsKey('limitType')) {
      throw Exception(
          json['message'] ?? 'Content moderation rejected the image.');
    }
    final uuids = json['uuids'] as List<dynamic>?;
    if (uuids == null || uuids.isEmpty) {
      throw Exception('No model uuid returned: ${response.body}');
    }
    return uuids.first.toString();
  }

  /// Returns a map with keys: codeStatus (int), message, modelUrl, imageUrl.
  Future<Map<String, dynamic>> retrieve(String uuid) async {
    final response = await http.post(
      Uri.parse(_retrieveUrl),
      headers: <String, String>{
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(<String, dynamic>{'uuid': uuid}),
    );
    if (response.statusCode != 200) {
      throw Exception(
          'Retrieve failed (${response.statusCode}): ${response.body}');
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<File> download(String url, String outPath) async {
    final response = await http.get(Uri.parse(url));
    if (response.statusCode != 200) {
      throw Exception('Download failed (${response.statusCode})');
    }
    final file = File(outPath);
    await file.writeAsBytes(response.bodyBytes);
    return file;
  }
}
