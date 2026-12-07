import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/api/api_client.dart';
import 'plant_id_card.dart';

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
    this.photo,
    this.photoCount = 1,
  });

  /// How sure a diagnosis must be before we call it one.
  static const double sureAt = 0.8;

  /// Photos of the same plant checked together for this result.
  final int photoCount;

  /// How sure the check is: of the top problem when there is one, else of
  /// the health verdict.
  double? get certainty => hasProblem && diseases.isNotEmpty
      ? diseases.first.probability
      : healthConfidence;

  /// 80% or more: we can call it a diagnosis.
  bool get isSure => (certainty ?? 0) >= sureAt;

  final bool notAPlant;
  final bool? healthy;
  final double? healthConfidence;
  final List<DiseaseSuggestion> diseases;
  final bool hasDiseaseSection;

  /// The photo that was checked (saved with the result in the plant's
  /// check-up history).
  final Uint8List? photo;

  PlantDiagnosis withPhoto(Uint8List bytes, {int count = 1}) => PlantDiagnosis(
        notAPlant: notAPlant,
        healthy: healthy,
        healthConfidence: healthConfidence,
        diseases: diseases,
        hasDiseaseSection: hasDiseaseSection,
        photo: bytes,
        photoCount: count,
      );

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
    this.plants = const [],
    this.productIds = const [],
  });

  /// Store products the answer recommends (their ids), shown as cards.
  final List<String> productIds;

  /// Typed by the user or replied by the chat service.
  final String? text;
  final bool isUser;
  final Uint8List? imageBytes;
  final PlantDiagnosis? diagnosis;
  final DoctorError? error;
  final String? errorDetail;

  /// The user's "please analyze this photo" bubble.
  final bool isAnalyzeRequest;

  /// Which plant the photo shows, best guess first (photo replies only).
  final List<PlantGuess> plants;
}

class _DoctorException implements Exception {
  const _DoctorException(this.error, [this.detail]);

  final DoctorError error;
  final String? detail;
}

class AiDoctorController extends ChangeNotifier {
  /// Photo and/or question, answered in one go (backend/routes/plantcare.js).
  static const String _doctorUrl = '$kApiBase/doctor';

  final ImagePicker _imagePicker = ImagePicker();

  XFile? selectedImage;
  Uint8List? selectedImageBytes;

  bool isAnalyzing = false;
  bool isSendingMessage = false;

  /// Photos of the plant being checked, sent again with a new photo of the
  /// same plant so they're checked together (at most 4).
  final List<(Uint8List, String, MediaType)> _samePlant = [];

  /// The next photo is another one of the same plant (after an unsure
  /// result), not a new plant.
  bool addingToSamePlant = false;

  /// Photos already checked for the current plant.
  int get samePlantPhotos => _samePlant.length;

  /// Picks another photo of the plant just checked; it's sent together with
  /// the earlier ones.
  Future<void> addPhotoOfSamePlant(ImageSource source) async {
    addingToSamePlant = true;
    await pickImage(source);
    if (selectedImage == null) addingToSamePlant = false;
    notifyListeners();
  }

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
    addingToSamePlant = false;
    _clearError();
    notifyListeners();
  }

  /// Sends what the user wrote and/or the attached photo in one message.
  /// The server says which plant it is, checks its health, and answers the
  /// question using that check (POST /doctor).
  ///
  /// The earlier turns go along, so a follow-up ("and how often do I water
  /// it?") is about the same plant. [lang] is the app language ('ar'/'en').
  Future<void> send(String text, {String lang = 'ar'}) async {
    final String message = text.trim();
    final XFile? image = selectedImage;
    if (message.isEmpty && image == null) {
      _setError(DoctorError.noImage);
      notifyListeners();
      return;
    }
    if (isAnalyzing || isSendingMessage) return;

    _clearError();
    if (image != null) {
      isAnalyzing = true;
    } else {
      isSendingMessage = true;
    }
    notifyListeners();

    try {
      Uint8List? imageBytes;
      MediaType? mediaType;
      if (image != null) {
        imageBytes = await image.readAsBytes();
        final String extension = image.name.split('.').last.toLowerCase();
        mediaType = switch (extension) {
          'png' => MediaType('image', 'png'),
          'webp' => MediaType('image', 'webp'),
          'jpg' || 'jpeg' => MediaType('image', 'jpeg'),
          _ => throw const _DoctorException(DoctorError.unsupportedFormat),
        };
      }

      // What was said before this message, as plain text.
      final history = _history();

      messages.add(
        ChatMessage(
          isUser: true,
          text: message.isEmpty ? null : message,
          imageBytes: imageBytes,
          isAnalyzeRequest: imageBytes != null && message.isEmpty,
        ),
      );
      selectedImage = null;
      selectedImageBytes = null;
      notifyListeners();

      final request = http.MultipartRequest('POST', Uri.parse(_doctorUrl));
      if (message.isNotEmpty) request.fields['message'] = message;
      request.fields['lang'] = lang;
      if (history.isNotEmpty) request.fields['history'] = jsonEncode(history);
      if (imageBytes != null) {
        // A new plant starts a new set; another photo of the same plant
        // joins the earlier ones (the oldest drops after 4).
        if (!addingToSamePlant) _samePlant.clear();
        _samePlant.add((imageBytes, image!.name, mediaType!));
        if (_samePlant.length > 4) _samePlant.removeAt(0);
        addingToSamePlant = false;
        for (final (bytes, name, type) in _samePlant) {
          request.files.add(
            http.MultipartFile.fromBytes(
              'image',
              bytes,
              filename: name,
              contentType: type,
            ),
          );
        }
      }

      final streamed =
          await request.send().timeout(const Duration(seconds: 90));
      final response = await http.Response.fromStream(streamed);
      _checkStatus(response);

      final dynamic decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! Map<String, dynamic>) {
        throw const _DoctorException(DoctorError.unexpectedResponse);
      }
      final dynamic health = decoded['health'];
      final dynamic reply = decoded['reply'];
      final productIds = [
        for (final p in (decoded['products'] as List? ?? const []))
          if (p is String) p,
      ];
      final plants = [
        for (final p in (decoded['plants'] as List? ?? const []))
          if (p is Map<String, dynamic>) PlantGuess.fromJson(p),
      ];
      final diagnosis = health is Map<String, dynamic>
          ? _parse(health).withPhoto(
              imageBytes!,
              count: (decoded['photos'] as num?)?.toInt() ?? 1,
            )
          : null;
      final replyText =
          reply is String && reply.trim().isNotEmpty ? reply.trim() : null;
      if (diagnosis == null && replyText == null) {
        throw const _DoctorException(DoctorError.emptyReply);
      }
      messages.add(
        ChatMessage(
          isUser: false,
          diagnosis: diagnosis,
          plants: diagnosis?.notAPlant == true ? const [] : plants,
          text: replyText,
          productIds: productIds,
        ),
      );
    } catch (e, stackTrace) {
      debugPrint('Plant doctor error: $e');
      debugPrintStack(stackTrace: stackTrace);
      _reportError(e);
    } finally {
      isAnalyzing = false;
      isSendingMessage = false;
      notifyListeners();
    }
  }

  /// The last turns for the server: { role: user|assistant, text }. A photo
  /// turn is written as what the check found, so later questions know it.
  List<Map<String, String>> _history() {
    final out = <Map<String, String>>[];
    for (final m in messages) {
      if (m.error != null) continue;
      if (m.isUser) {
        final parts = [
          if (m.imageBytes != null) '[sent a photo of the plant]',
          if (m.text != null) m.text!,
        ];
        if (parts.isNotEmpty) {
          out.add({'role': 'user', 'text': parts.join(' ')});
        }
      } else {
        final parts = [
          if (m.plants.isNotEmpty)
            'Photo check: the plant is ${m.plants.first.commonNames.isNotEmpty ? m.plants.first.commonNames.first : m.plants.first.name} (${m.plants.first.name}).',
          if (m.diagnosis != null && !m.diagnosis!.notAPlant)
            'Health check: ${m.diagnosis!.summary()}',
          if (m.text != null) m.text!,
        ];
        if (parts.isNotEmpty) {
          out.add({'role': 'assistant', 'text': parts.join('\n')});
        }
      }
    }
    return out.length > 12 ? out.sublist(out.length - 12) : out;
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
