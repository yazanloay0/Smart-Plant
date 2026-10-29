import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';

class ChatMessage {
  final String text;
  final bool isUser;
  final String? imagePath;
  final Uint8List? imageBytes;

  const ChatMessage({
    required this.text,
    required this.isUser,
    this.imagePath,
    this.imageBytes,
  });
}

class AiDoctorController extends ChangeNotifier {
  // Backend running on the same computer.
  static const String _apiUrl = 'http://127.0.0.1:8000/analyze';
  static const String _chatApiUrl = 'http://127.0.0.1:8000/chat';

  final ImagePicker _imagePicker = ImagePicker();

  XFile? selectedImage;
  Uint8List? selectedImageBytes;

  bool isAnalyzing = false;
  bool isSendingMessage = false;

  String? errorMessage;

  final List<ChatMessage> messages = [
    const ChatMessage(
      text: 'Hi! I am your AI Plant Doctor. Upload a photo of your plant, '
          'and I will help you identify possible health problems and '
          'recommend treatments.',
      isUser: false,
    ),
  ];

  /// Select an image from the camera or gallery.
  Future<void> pickImage(ImageSource source) async {
    try {
      errorMessage = null;

      final XFile? image = await _imagePicker.pickImage(
        source: source,
        imageQuality: 85,
      );

      if (image == null) return;

      final Uint8List bytes = await image.readAsBytes();

      selectedImage = image;
      selectedImageBytes = bytes;

      notifyListeners();
    } catch (e, stackTrace) {
      debugPrint('Image picker error: $e');
      debugPrintStack(stackTrace: stackTrace);

      errorMessage = 'Could not select the image. Please try again.';
      notifyListeners();
    }
  }

  /// Clear the selected image.
  void clearSelectedImage() {
    selectedImage = null;
    selectedImageBytes = null;
    errorMessage = null;
    notifyListeners();
  }

  /// Compatibility with the existing ai_doctor.dart screen.
  void removeSelectedImage() {
    clearSelectedImage();
  }

  /// Analyze the selected plant image using the backend.
  Future<void> analyzeSelectedImage() async {
    final XFile? image = selectedImage;

    if (image == null) {
      errorMessage = 'Please select an image first.';
      notifyListeners();
      return;
    }

    if (isAnalyzing) return;

    isAnalyzing = true;
    errorMessage = null;

    notifyListeners();

    try {
      // Read bytes instead of using dart:io File.
      // This supports Flutter Web and mobile platforms.
      final Uint8List imageBytes = await image.readAsBytes();

      final String extension = image.name.split('.').last.toLowerCase();

      late final MediaType mediaType;

      switch (extension) {
        case 'png':
          mediaType = MediaType('image', 'png');
          break;
        case 'webp':
          mediaType = MediaType('image', 'webp');
          break;
        case 'jpg':
        case 'jpeg':
          mediaType = MediaType('image', 'jpeg');
          break;
        default:
          throw Exception(
            'Unsupported image format. Please select a JPG, PNG, or WEBP image.',
          );
      }

      // Add the user's image to the conversation.
      messages.add(
        ChatMessage(
          text: 'Please analyze this plant and check its health.',
          isUser: true,
          imagePath: image.path,
          imageBytes: imageBytes,
        ),
      );

      selectedImage = null;
      selectedImageBytes = null;

      notifyListeners();

      final request = http.MultipartRequest(
        'POST',
        Uri.parse(_apiUrl),
      );

      request.files.add(
        http.MultipartFile.fromBytes(
          'image',
          imageBytes,
          filename: image.name,
          contentType: mediaType,
        ),
      );

      final streamedResponse = await request.send().timeout(
            const Duration(seconds: 60),
          );

      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(
          'Image analysis failed (${response.statusCode}): '
          '${_extractError(response.body)}',
        );
      }

      final dynamic decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception('The backend returned an unexpected response.');
      }

      final dynamic result = decoded['result'];

      if (result is Map<String, dynamic>) {
        messages.add(
          ChatMessage(
            text: _formatResult(result),
            isUser: false,
          ),
        );
      } else {
        messages.add(
          ChatMessage(
            text: _formatUnexpectedResult(decoded),
            isUser: false,
          ),
        );
      }
    } catch (e, stackTrace) {
      debugPrint('Plant analysis error: $e');
      debugPrintStack(stackTrace: stackTrace);

      final String message = _friendlyError(e);

      errorMessage = message;

      messages.add(
        ChatMessage(
          text: message,
          isUser: false,
        ),
      );
    } finally {
      isAnalyzing = false;
      notifyListeners();
    }
  }

  /// Send a text message to the AI chat endpoint.
  Future<void> sendMessage(String text) async {
    final String message = text.trim();

    if (message.isEmpty || isSendingMessage) return;

    errorMessage = null;

    messages.add(
      ChatMessage(
        text: message,
        isUser: true,
      ),
    );

    isSendingMessage = true;
    notifyListeners();

    try {
      final response = await http
          .post(
            Uri.parse(_chatApiUrl),
            headers: const {
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'message': message,
            }),
          )
          .timeout(const Duration(seconds: 60));

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(
          'Chat request failed (${response.statusCode}): '
          '${_extractError(response.body)}',
        );
      }

      final dynamic decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception(
          'The chat endpoint returned an unexpected response.',
        );
      }

      final dynamic reply = decoded['reply'];

      if (reply == null || reply.toString().trim().isEmpty) {
        throw Exception('The AI returned an empty response.');
      }

      messages.add(
        ChatMessage(
          text: reply.toString(),
          isUser: false,
        ),
      );
    } catch (e, stackTrace) {
      debugPrint('AI chat error: $e');
      debugPrintStack(stackTrace: stackTrace);

      final String message = _friendlyError(e);

      errorMessage = message;

      messages.add(
        ChatMessage(
          text: message,
          isUser: false,
        ),
      );
    } finally {
      isSendingMessage = false;
      notifyListeners();
    }
  }

  /// Format the Plant.id response into a readable diagnosis.
  String _formatResult(Map<String, dynamic> result) {
    final StringBuffer output = StringBuffer();

    final dynamic isPlant = result['is_plant'];
    final dynamic isHealthy = result['is_healthy'];
    final dynamic disease = result['disease'];

    if (isPlant is Map<String, dynamic>) {
      final dynamic probability = isPlant['probability'];

      if (isPlant['binary'] == false ||
          (probability is num && probability < 0.5)) {
        return 'I could not confidently identify this image as a plant. '
            'Please upload a clear photo of the plant or its leaves.';
      }
    }

    output.writeln('🌿 Plant Health Assessment');
    output.writeln();

    if (isHealthy is Map<String, dynamic>) {
      final dynamic probability = isHealthy['probability'];
      final dynamic binary = isHealthy['binary'];

      if (binary == true) {
        output.writeln('✅ The plant appears healthy.');
      } else if (binary == false) {
        output.writeln('⚠️ The plant may have a health problem.');
      }

      if (probability is num) {
        output.writeln(
          'Health assessment confidence: '
          '${(probability * 100).toStringAsFixed(1)}%',
        );
      }

      output.writeln();
    }

    if (disease is Map<String, dynamic>) {
      final dynamic suggestions = disease['suggestions'];

      if (suggestions is List && suggestions.isNotEmpty) {
        output.writeln('🔎 Possible diseases or problems:');
        output.writeln();

        for (final dynamic item in suggestions.take(3)) {
          if (item is! Map<String, dynamic>) continue;

          final String name = item['name']?.toString() ?? 'Unknown condition';

          final dynamic probability = item['probability'];

          output.writeln(
            '• $name'
            '${probability is num ? ' (${(probability * 100).toStringAsFixed(1)}%)' : ''}',
          );

          final dynamic details = item['details'];

          if (details is Map<String, dynamic>) {
            final String? description = _readText(
              details['description'],
            );

            if (description != null) {
              output.writeln(description);
            }

            final dynamic treatment = details['treatment'];

            if (treatment is Map<String, dynamic>) {
              _writeTreatmentList(
                output,
                'Biological treatment',
                treatment['biological'],
              );

              _writeTreatmentList(
                output,
                'Chemical treatment',
                treatment['chemical'],
              );

              _writeTreatmentList(
                output,
                'Prevention',
                treatment['prevention'],
              );
            }
          }

          output.writeln();
        }
      } else {
        output.writeln(
          'No specific disease was confidently identified.',
        );
        output.writeln();
      }
    }

    final String currentOutput = output.toString().trim();

    if (currentOutput == '🌿 Plant Health Assessment') {
      output.writeln(
        'The image was analyzed, but the backend did not return enough '
        'health details to provide a specific assessment.',
      );
    }

    output.writeln();
    output.write(
      'Note: This is an AI-based assessment, not a definitive diagnosis. '
      'Check the plant and its growing conditions before applying treatment.',
    );

    return output.toString().trim();
  }

  void _writeTreatmentList(
    StringBuffer output,
    String heading,
    dynamic items,
  ) {
    if (items is! List || items.isEmpty) return;

    output.writeln('$heading:');

    for (final dynamic item in items.take(3)) {
      final String? text = _readText(item);

      if (text != null) {
        output.writeln('  • $text');
      }
    }
  }

  String? _readText(dynamic value) {
    if (value == null) return null;

    if (value is String) {
      final String text = value.trim();
      return text.isEmpty ? null : text;
    }

    if (value is Map<String, dynamic>) {
      final dynamic description = value['description'];

      if (description is String && description.trim().isNotEmpty) {
        return description.trim();
      }

      final dynamic name = value['name'];

      if (name is String && name.trim().isNotEmpty) {
        return name.trim();
      }
    }

    return null;
  }

  String _formatUnexpectedResult(Map<String, dynamic> decoded) {
    final dynamic message = decoded['message'];
    final dynamic detail = decoded['detail'];

    if (message is String && message.trim().isNotEmpty) {
      return 'The backend returned this message:\n$message';
    }

    if (detail != null) {
      return 'The backend returned an unexpected response:\n'
          '${detail.toString()}';
    }

    return 'The image was sent, but the backend response did not contain '
        'the expected "result" object.\n\n'
        'Response received:\n'
        '${const JsonEncoder.withIndent('  ').convert(decoded)}';
  }

  String _extractError(String body) {
    try {
      final dynamic decoded = jsonDecode(body);

      if (decoded is Map<String, dynamic>) {
        final dynamic detail = decoded['detail'];
        final dynamic message = decoded['message'];

        if (detail != null) return detail.toString();
        if (message != null) return message.toString();
      }
    } catch (_) {
      // The response body was not JSON.
    }

    return body.isEmpty ? 'No error details were provided.' : body;
  }

  String _friendlyError(Object error) {
    final String details = error.toString();

    if (details.contains('Failed to fetch') ||
        details.contains('XMLHttpRequest error') ||
        details.contains('ClientException')) {
      return 'Could not connect to the backend. Make sure the backend is '
          'running at http://127.0.0.1:8000 and CORS is enabled in FastAPI.';
    }

    if (details.contains('TimeoutException')) {
      return 'The request took too long. Please try again.';
    }

    if (details.contains('SocketException')) {
      return 'The backend could not be reached. Check that the server is '
          'running at http://127.0.0.1:8000.';
    }

    return 'Sorry, I could not complete the request.\n$details';
  }

  @override
  void dispose() {
    super.dispose();
  }
}
