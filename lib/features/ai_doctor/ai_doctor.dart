import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

class AiDoctorScreen extends StatefulWidget {
  const AiDoctorScreen({super.key});

  @override
  State<AiDoctorScreen> createState() => _AiDoctorScreenState();
}

class _AiDoctorScreenState extends State<AiDoctorScreen> {
  final ImagePicker _picker = ImagePicker();

  // Android Emulator connects to the computer through 10.0.2.2
  static const String _apiUrl = 'http://10.0.2.2:8000/analyze';

  XFile? _selectedImage;
  bool _isPickingImage = false;
  bool _isAnalyzing = false;

  Map<String, dynamic>? _analysis;
  String? _errorMessage;

  Future<void> _pickImage(ImageSource source) async {
    try {
      final image = await _picker.pickImage(
        source: source,
        imageQuality: 85,
      );

      if (!mounted) return;

      if (image != null) {
        setState(() {
          _selectedImage = image;
          _analysis = null;
          _errorMessage = null;
        });
      }
    } catch (_) {
      if (!mounted) return;
      _showMessage('Could not open the camera or gallery.');
    } finally {
      if (mounted) {
        setState(() => _isPickingImage = false);
      }
    }
  }

  void _showImageOptions() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Wrap(
            children: [
              const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: Text(
                  'Choose an option',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(
                  Icons.camera_alt_outlined,
                  color: Color(0xFF34785A),
                ),
                title: const Text('Take a Photo'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.photo_library_outlined,
                  color: Color(0xFF34785A),
                ),
                title: const Text('Choose from Gallery'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _pickImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _analyzePlant() async {
    if (_selectedImage == null || _isAnalyzing) return;

    setState(() {
      _isAnalyzing = true;
      _analysis = null;
      _errorMessage = null;
    });

    try {
      final file = File(_selectedImage!.path);
      final bytes = await file.readAsBytes();

      final name = _selectedImage!.name.toLowerCase();
      final MediaType mediaType;

      if (name.endsWith('.png')) {
        mediaType = MediaType('image', 'png');
      } else if (name.endsWith('.webp')) {
        mediaType = MediaType('image', 'webp');
      } else {
        mediaType = MediaType('image', 'jpeg');
      }

      final request = http.MultipartRequest(
        'POST',
        Uri.parse(_apiUrl),
      );

      request.files.add(
        http.MultipartFile.fromBytes(
          'image',
          bytes,
          filename: _selectedImage!.name,
          contentType: mediaType,
        ),
      );

      final streamedResponse = await request.send().timeout(
            const Duration(seconds: 60),
          );

      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode != 200) {
        String message = 'Analysis failed (${response.statusCode}).';

        try {
          final body = jsonDecode(response.body);
          if (body is Map && body['detail'] != null) {
            message = body['detail'].toString();
          }
        } catch (_) {}

        throw Exception(message);
      }

      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw Exception('The server returned an unexpected response.');
      }

      if (!mounted) return;
      setState(() {
        _analysis = decoded;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() => _isAnalyzing = false);
      }
    }
  }

  String _percent(dynamic value) {
    if (value is! num) return 'Unavailable';
    return '${(value * 100).toStringAsFixed(1)}%';
  }

  @override
  Widget build(BuildContext context) {
    final result = _analysis?['result'];
    final plantCheck = result is Map ? result['is_plant'] : null;
    final isPlant = plantCheck is Map ? plantCheck['binary'] == true : false;
    final diseaseData = result is Map ? result['disease'] : null;
    final suggestions = diseaseData is Map && diseaseData['suggestions'] is List
        ? diseaseData['suggestions'] as List
        : <dynamic>[];

    final healthData = result is Map ? result['is_healthy'] : null;
    final isHealthy = healthData is Map && healthData['binary'] == true;

    return Scaffold(
      backgroundColor: SpColors.surface,
      appBar: AppBar(
        backgroundColor: SpColors.surface,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'AI Plant Doctor',
          style: SpTypography.titleMd.copyWith(
            color: SpColors.onSurface,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFFE4F0E4),
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Column(
              children: [
                Icon(
                  Icons.eco_outlined,
                  size: 70,
                  color: Color(0xFF34785A),
                ),
                SizedBox(height: 16),
                Text(
                  'Your Plant Health Assistant',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF285C43),
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  'Take a photo of your plant leaf to check '
                  'for possible diseases and get care advice.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.5,
                    color: Color(0xFF496653),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          Text(
            'Check Your Plant',
            style: SpTypography.titleMd.copyWith(
              color: SpColors.onSurface,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFDCE8DC)),
            ),
            child: Column(
              children: [
                if (_selectedImage == null)
                  const Icon(
                    Icons.add_a_photo_outlined,
                    size: 48,
                    color: Color(0xFF34785A),
                  )
                else
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.file(
                      File(_selectedImage!.path),
                      height: 220,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                const SizedBox(height: 12),
                Text(
                  _selectedImage == null
                      ? 'Upload a plant photo'
                      : 'Photo selected successfully',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _selectedImage == null
                      ? 'Choose a clear photo of the affected leaf.'
                      : 'Make sure the affected leaf is clearly visible.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey.shade600),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _isPickingImage ? null : _showImageOptions,
                    icon: Icon(
                      _selectedImage == null
                          ? Icons.add_a_photo_outlined
                          : Icons.edit_outlined,
                    ),
                    label: Text(
                      _isPickingImage
                          ? 'Opening...'
                          : _selectedImage == null
                              ? 'Choose Photo'
                              : 'Change Photo',
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF34785A),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
                if (_selectedImage != null) ...[
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _isAnalyzing ? null : _analyzePlant,
                      icon: _isAnalyzing
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.biotech_outlined),
                      label: Text(
                        _isAnalyzing ? 'Analyzing...' : 'Analyze Plant',
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF285C43),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: _isAnalyzing
                        ? null
                        : () {
                            setState(() {
                              _selectedImage = null;
                              _analysis = null;
                              _errorMessage = null;
                            });
                          },
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Remove Photo'),
                  ),
                ],
              ],
            ),
          ),
          if (_isAnalyzing) ...[
            const SizedBox(height: 20),
            const Center(child: CircularProgressIndicator()),
            const SizedBox(height: 8),
            const Center(
              child: Text('Checking your plant. Please wait...'),
            ),
          ],
          if (_errorMessage != null) ...[
            const SizedBox(height: 20),
            _ResultCard(
              title: 'Analysis could not be completed',
              child: Text(_errorMessage!),
            ),
          ],
          if (_analysis != null) ...[
            const SizedBox(height: 24),
            _ResultCard(
              title: 'Analysis Results',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isPlant
                        ? 'Plant detected'
                        : 'The image may not contain a plant',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  if (plantCheck is Map)
                    Text(
                      'Plant detection confidence: '
                      '${_percent(plantCheck['probability'])}',
                    ),
                  const SizedBox(height: 12),
                  Text(
                    isHealthy
                        ? 'The AI classified the plant as healthy.'
                        : 'The AI flagged a possible health issue.',
                    style: const TextStyle(fontSize: 15),
                  ),
                  if (healthData is Map)
                    Text(
                      'Healthy classification confidence: '
                      '${_percent(healthData['probability'])}',
                    ),
                  if (suggestions.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    const Text(
                      'Possible conditions',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                      ),
                    ),
                    const SizedBox(height: 8),
                    for (final item in suggestions.take(3))
                      if (item is Map) ...[
                        const Divider(),
                        Text(
                          item['name']?.toString() ?? 'Unknown condition',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          'AI confidence: ${_percent(item['probability'])}',
                        ),
                        if (item['details'] is Map &&
                            item['details']['description'] != null) ...[
                          const SizedBox(height: 6),
                          Text(item['details']['description'].toString()),
                        ],
                        if (item['details'] is Map &&
                            item['details']['treatment'] is Map) ...[
                          const SizedBox(height: 10),
                          const Text(
                            'Care recommendations',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          ..._treatmentLines(
                            item['details']['treatment'] as Map,
                          ),
                        ],
                      ],
                  ] else ...[
                    const SizedBox(height: 12),
                    const Text(
                      'The AI did not return a possible condition. '
                      'Try a clear photo of the affected leaf.',
                    ),
                  ],
                  const SizedBox(height: 12),
                  const Text(
                    'Note: AI results are estimates, not a confirmed '
                    'diagnosis. Low-confidence suggestions should be '
                    'checked before treating the plant.',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 24),
          Text(
            'How It Works',
            style: SpTypography.titleMd.copyWith(
              color: SpColors.onSurface,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          const _StepTile(
            number: '1',
            title: 'Upload a photo',
            subtitle: 'Take a picture or select one from your gallery.',
          ),
          const _StepTile(
            number: '2',
            title: 'Analyze the plant',
            subtitle: 'The AI service checks the image for possible issues.',
          ),
          const _StepTile(
            number: '3',
            title: 'Get care advice',
            subtitle: 'View recommendations based on the result.',
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  List<Widget> _treatmentLines(Map treatment) {
    final lines = <Widget>[];

    for (final category in ['biological', 'prevention', 'chemical']) {
      final items = treatment[category];

      if (items is List && items.isNotEmpty) {
        lines.add(
          Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 4),
            child: Text(
              category[0].toUpperCase() + category.substring(1),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        );

        for (final item in items.take(3)) {
          lines.add(
            Padding(
              padding: const EdgeInsets.only(left: 8, bottom: 5),
              child: Text('• $item'),
            ),
          );
        }
      }
    }

    return lines;
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({
    required this.title,
    required this.child,
  });

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFDCE8DC)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: Color(0xFF285C43),
            ),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _StepTile extends StatelessWidget {
  const _StepTile({
    required this.number,
    required this.title,
    required this.subtitle,
  });

  final String number;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 4),
      leading: CircleAvatar(
        backgroundColor: const Color(0xFFDCEBDD),
        child: Text(
          number,
          style: const TextStyle(
            color: Color(0xFF34785A),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(subtitle),
    );
  }
}
