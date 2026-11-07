import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../core/config/api_keys.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../application/image_to_3d_service.dart';

class Create3DScreen extends StatefulWidget {
  const Create3DScreen({super.key});

  @override
  State<Create3DScreen> createState() => _Create3DScreenState();
}

class _Create3DScreenState extends State<Create3DScreen> {
  final ImagePicker _picker = ImagePicker();
  Uint8List? _imageBytes;
  String _imageName = 'image.jpg';
  bool _busy = false;
  String _status = 'Pick a photo to convert to a 3D model.';
  String? _generatedPath;

  Future<void> _pickImage() async {
    final picked =
        await _picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (picked == null) return;
    final bytes = await picked.readAsBytes();
    setState(() {
      _imageBytes = bytes;
      _imageName = picked.name.isNotEmpty ? picked.name : 'image.jpg';
      _generatedPath = null;
      _status = 'Ready to generate.';
    });
  }

  Future<void> _generate() async {
    if (kIsWeb) {
      setState(() => _status = 'Photo to 3D requires a mobile device.');
      return;
    }
    final bytes = _imageBytes;
    if (bytes == null) return;
    setState(() {
      _busy = true;
      _status = 'Uploading image...';
    });
    try {
      final service = ImageTo3DService(token: ApiKeys.neural4d);
      final uuid = await service.createTask(bytes, _imageName);
      setState(() => _status = 'Generating 3D model...');
      String? modelUrl;
      for (int i = 0; i < 180; i++) {
        await Future<void>.delayed(const Duration(seconds: 5));
        final result = await service.retrieve(uuid);
        final code = result['codeStatus'];
        if (mounted) {
          setState(
              () => _status = result['message']?.toString() ?? 'Generating...');
        }
        if (code == 0) {
          modelUrl = result['modelUrl'] as String?;
          break;
        }
        if (code == -1) throw Exception('Invalid or expired token.');
        if (code == -2) throw Exception('Model uuid not found.');
        if (code == -3) {
          throw Exception(result['message'] ?? 'Generation failed.');
        }
      }
      if (modelUrl == null) throw Exception('Timed out waiting for model.');
      setState(() => _status = 'Downloading model...');
      final dir = await getApplicationDocumentsDirectory();
      final outPath =
          '${dir.path}/generated_${DateTime.now().millisecondsSinceEpoch}.glb';
      final file = await service.download(modelUrl, outPath);
      if (!mounted) return;
      setState(() {
        _generatedPath = file.path;
        _status = 'Model ready. Tap "View in AR" to place it.';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _status = 'Error: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _viewInAr() {
    final path = _generatedPath;
    if (path == null) return;
    context.push(
      Uri(
        path: '/ar-preview',
        queryParameters: <String, String>{
          'model': path,
          'title': 'Generated plant',
          'source': 'file',
        },
      ).toString(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SpColors.surface,
      appBar: AppBar(
        backgroundColor: SpColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          tooltip: 'Back',
          icon: const Icon(Icons.arrow_back_rounded, color: SpColors.onSurface),
          onPressed: () => context.pop(),
        ),
        title: Text(
          'Photo to 3D',
          style: SpTypography.titleMd.copyWith(color: SpColors.onSurface),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: DecoratedBox(
                    decoration: const BoxDecoration(
                        color: SpColors.surfaceContainerLowest),
                    child: _imageBytes != null
                        ? Image.memory(_imageBytes!, fit: BoxFit.contain)
                        : const Center(
                            child: Icon(Icons.add_photo_alternate_rounded,
                                size: 64),
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(_status,
                  style: SpTypography.labelSm
                      .copyWith(color: SpColors.onSurfaceVariant)),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _busy ? null : _pickImage,
                      icon: const Icon(Icons.photo_library_rounded),
                      label: const Text('Pick photo'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed:
                          (_busy || _imageBytes == null) ? null : _generate,
                      icon: const Icon(Icons.auto_awesome_rounded),
                      label: const Text('Generate'),
                    ),
                  ),
                ],
              ),
              if (_generatedPath != null) ...[
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: _viewInAr,
                  icon: const Icon(Icons.view_in_ar_rounded),
                  label: const Text('View in AR'),
                ),
              ],
              if (_busy) ...[
                const SizedBox(height: 12),
                const LinearProgressIndicator(),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
