import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';

/// What went wrong. The screen turns it into translated text.
enum DoctorError {
  pickFailed,
  noImage,
  unsupportedFormat,
  cannotConnect,
  timeout,
  unexpectedResponse,
  emptyReply,
  serverError,
  unknown,
}

class DiseaseSuggestion {
  const DiseaseSuggestion({
    required this.name,
    this.probability,
    this.description,
    this.biological = const [],
    this.chemical = const [],
    this.prevention = const [],
  });

  /// Disease names and details come from the analysis service as sent.
  final String name;
  final double? probability;
  final String? description;
  final List<String> biological;
  final List<String> chemical;
  final List<String> prevention;
}

/// Structured result of a photo analysis.
class PlantDiagnosis {
  const PlantDiagnosis({
    this.notAPlant = false,
    this.healthy,
    this.healthConfidence,
    this.diseases = const [],
    this.hasDiseaseSection = false,
  });

  final bool notAPlant;
  final bool? healthy;
  final double? healthConfidence;
  final List<DiseaseSuggestion> diseases;
  final bool hasDiseaseSection;

  bool get hasProblem => healthy == false || diseases.isNotEmpty;

  /// One-line summary used when saving the result to a garden plant.
  String summary() {
    if (notAPlant) return '-';
    if (diseases.isNotEmpty) {
      return diseases
          .map((d) => d.probability == null
              ? d.name
              : '${d.name} (${(d.probability! * 100).toStringAsFixed(0)}%)')
          .join(', ');
    }
    return healthy == false ? '?' : '✓';
  }
}

class ChatMessage {
  const ChatMessage({
    this.text,
    required this.isUser,
    this.imageBytes,
    this.diagnosis,
    this.error,
    this.errorDetail,
    this.isAnalyzeRequest = false,
  });

  /// Typed by the user or replied by the chat service.
  final String? text;
  final bool isUser;
  final Uint8List? imageBytes;
  final PlantDiagnosis? diagnosis;
  final DoctorError? error;
  final String? errorDetail;

  /// The user's "please analyze this photo" bubble.
  final bool isAnalyzeRequest;
}

class _DoctorException implements Exception {
  const _DoctorException(this.error, [this.detail]);

  final DoctorError error;
  final String? detail;
}

class AiDoctorController extends ChangeNotifier {
  static const String _apiUrl = 'http://127.0.0.1:8000/analyze';
  static const String _chatApiUrl = 'http://127.0.0.1:8000/chat';

  final ImagePicker _imagePicker = ImagePicker();

  XFile? selectedImage;
  Uint8List? selectedImageBytes;

  bool isAnalyzing = false;
  bool isSendingMessage = false;

  DoctorError? error;
  String? errorDetail;

  /// Starts empty so the screen shows its welcome panel and topic cards.
  final List<ChatMessage> messages = [];

  void _setError(DoctorError e, [String? detail]) {
    error = e;
    errorDetail = detail;
  }

  void _clearError() {
    error = null;
    errorDetail = null;
  }

  Future<void> pickImage(ImageSource source) async {
    try {
      _clearError();
      final XFile? image = await _imagePicker.pickImage(
        source: source,
        imageQuality: 85,
      );
      if (image == null) return;

      selectedImage = image;
      selectedImageBytes = await image.readAsBytes();
      notifyListeners();
    } catch (e, stackTrace) {
      debugPrint('Image picker error: $e');
      debugPrintStack(stackTrace: stackTrace);
      _setError(DoctorError.pickFailed);
      notifyListeners();
    }
  }

  void removeSelectedImage() {
    selectedImage = null;
    selectedImageBytes = null;
    _clearError();
    notifyListeners();
  }

  Future<void> analyzeSelectedImage() async {
    final XFile? image = selectedImage;
    if (image == null) {
      _setError(DoctorError.noImage);
      notifyListeners();
      return;
    }
    if (isAnalyzing) return;

    isAnalyzing = true;
    _clearError();
    notifyListeners();

    try {
      final Uint8List imageBytes = await image.readAsBytes();
      final String extension = image.name.split('.').last.toLowerCase();
      final MediaType mediaType = switch (extension) {
        'png' => MediaType('image', 'png'),
        'webp' => MediaType('image', 'webp'),
        'jpg' || 'jpeg' => MediaType('image', 'jpeg'),
        _ => throw const _DoctorException(DoctorError.unsupportedFormat),
      };

      messages.add(
        ChatMessage(
          isUser: true,
          imageBytes: imageBytes,
          isAnalyzeRequest: true,
        ),
      );
      selectedImage = null;
      selectedImageBytes = null;
      notifyListeners();

      final request = http.MultipartRequest('POST', Uri.parse(_apiUrl))
        ..files.add(
          http.MultipartFile.fromBytes(
            'image',
            imageBytes,
            filename: image.name,
            contentType: mediaType,
          ),
        );

      final streamed =
          await request.send().timeout(const Duration(seconds: 60));
      final response = await http.Response.fromStream(streamed);
      _checkStatus(response);

      final dynamic decoded = jsonDecode(response.body);
      final dynamic result =
          decoded is Map<String, dynamic> ? decoded['result'] : null;
      if (result is! Map<String, dynamic>) {
        throw _DoctorException(
          DoctorError.unexpectedResponse,
          decoded is Map<String, dynamic>
              ? (decoded['message'] ?? decoded['detail'])?.toString()
              : null,
        );
      }

      messages.add(ChatMessage(isUser: false, diagnosis: _parse(result)));
    } catch (e, stackTrace) {
      debugPrint('Plant analysis error: $e');
      debugPrintStack(stackTrace: stackTrace);
      _reportError(e);
    } finally {
      isAnalyzing = false;
      notifyListeners();
    }
  }

  Future<void> sendMessage(String text) async {
    final String message = text.trim();
    if (message.isEmpty || isSendingMessage) return;

    _clearError();
    messages.add(ChatMessage(text: message, isUser: true));
    isSendingMessage = true;
    notifyListeners();

    try {
      final response = await http
          .post(
            Uri.parse(_chatApiUrl),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({'message': message}),
          )
          .timeout(const Duration(seconds: 60));
      _checkStatus(response);

      final dynamic decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const _DoctorException(DoctorError.unexpectedResponse);
      }
      final dynamic reply = decoded['reply'];
      if (reply == null || reply.toString().trim().isEmpty) {
        throw const _DoctorException(DoctorError.emptyReply);
      }
      messages.add(ChatMessage(text: reply.toString(), isUser: false));
    } catch (e, stackTrace) {
      debugPrint('AI chat error: $e');
      debugPrintStack(stackTrace: stackTrace);
      _reportError(e);
    } finally {
      isSendingMessage = false;
      notifyListeners();
    }
  }

  void _checkStatus(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw _DoctorException(
        DoctorError.serverError,
        '${response.statusCode}: ${_extractError(response.body)}',
      );
    }
  }

  void _reportError(Object e) {
    final (DoctorError kind, String? detail) = switch (e) {
      _DoctorException(:final error, :final detail) => (error, detail),
      TimeoutException() => (DoctorError.timeout, null),
      http.ClientException() => (DoctorError.cannotConnect, null),
      _
          when e.toString().contains('SocketException') ||
              e.toString().contains('XMLHttpRequest') =>
        (DoctorError.cannotConnect, null),
      _ => (DoctorError.unknown, e.toString()),
    };
    _setError(kind, detail);
    messages.add(ChatMessage(isUser: false, error: kind, errorDetail: detail));
  }

  PlantDiagnosis _parse(Map<String, dynamic> result) {
    final dynamic isPlant = result['is_plant'];
    if (isPlant is Map<String, dynamic>) {
      final dynamic p = isPlant['probability'];
      if (isPlant['binary'] == false || (p is num && p < 0.5)) {
        return const PlantDiagnosis(notAPlant: true);
      }
    }

    bool? healthy;
    double? confidence;
    final dynamic isHealthy = result['is_healthy'];
    if (isHealthy is Map<String, dynamic>) {
      final dynamic b = isHealthy['binary'];
      if (b is bool) healthy = b;
      final dynamic p = isHealthy['probability'];
      if (p is num) confidence = p.toDouble();
    }

    final diseases = <DiseaseSuggestion>[];
    final dynamic disease = result['disease'];
    final dynamic suggestions =
        disease is Map<String, dynamic> ? disease['suggestions'] : null;
    if (suggestions is List) {
      for (final dynamic item in suggestions.take(3)) {
        if (item is! Map<String, dynamic>) continue;
        final dynamic details = item['details'];
        final dynamic treatment =
            details is Map<String, dynamic> ? details['treatment'] : null;
        List<String> list(String key) => treatment is Map<String, dynamic>
            ? _readList(treatment[key])
            : const [];
        final dynamic p = item['probability'];
        diseases.add(
          DiseaseSuggestion(
            name: item['name']?.toString() ?? '?',
            probability: p is num ? p.toDouble() : null,
            description: details is Map<String, dynamic>
                ? _readText(details['description'])
                : null,
            biological: list('biological'),
            chemical: list('chemical'),
            prevention: list('prevention'),
          ),
        );
      }
    }

    return PlantDiagnosis(
      healthy: healthy,
      healthConfidence: confidence,
      diseases: diseases,
      hasDiseaseSection: disease is Map<String, dynamic>,
    );
  }

  List<String> _readList(dynamic items) {
    if (items is! List) return const [];
    return [
      for (final dynamic item in items.take(3))
        if (_readText(item) case final String text) text,
    ];
  }

  String? _readText(dynamic value) {
    if (value is String) {
      final String text = value.trim();
      return text.isEmpty ? null : text;
    }
    if (value is Map<String, dynamic>) {
      return _readText(value['description']) ?? _readText(value['name']);
    }
    return null;
  }

  String _extractError(String body) {
    try {
      final dynamic decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        final dynamic detail = decoded['detail'] ?? decoded['message'];
        if (detail != null) return detail.toString();
      }
    } catch (_) {}
    return body;
  }
}
