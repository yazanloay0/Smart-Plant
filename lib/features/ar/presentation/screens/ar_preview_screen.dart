import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:vector_math/vector_math_64.dart' hide Colors;

import 'package:ar_flutter_plugin_plus/ar_flutter_plugin_plus.dart';
import 'package:ar_flutter_plugin_plus/datatypes/config_planedetection.dart';
import 'package:ar_flutter_plugin_plus/datatypes/hittest_result_types.dart';
import 'package:ar_flutter_plugin_plus/datatypes/node_types.dart';
import 'package:ar_flutter_plugin_plus/managers/ar_anchor_manager.dart';
import 'package:ar_flutter_plugin_plus/managers/ar_object_manager.dart';
import 'package:ar_flutter_plugin_plus/managers/ar_session_manager.dart';
import 'package:ar_flutter_plugin_plus/models/ar_anchor.dart';
import 'package:ar_flutter_plugin_plus/models/ar_hittest_result.dart';
import 'package:ar_flutter_plugin_plus/models/ar_node.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';

/// Interactive AR preview.
///
/// On a supported phone the rear camera opens and the bundled plant model can
/// be placed on a detected floor plane. Desktop and web show a still preview.
class ArPreviewScreen extends StatelessWidget {
  const ArPreviewScreen({
    super.key,
    required this.modelAsset,
    required this.title,
    this.imageAsset,
    this.source = 'asset',
  });

  final String modelAsset;
  final String title;
  final String? imageAsset;
  final String source;

  bool get _supportsAr =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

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
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: SpColors.onSurface,
          ),
          onPressed: () => context.pop(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: SpTypography.titleMd.copyWith(color: SpColors.onSurface),
            ),
            Text(
              'Augmented reality preview',
              style: SpTypography.labelSm.copyWith(color: SpColors.outline),
            ),
          ],
        ),
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(22),
                      child: DecoratedBox(
                        decoration: const BoxDecoration(
                          color: SpColors.surfaceContainerLowest,
                        ),
                        child: _supportsAr
                            ? _ArCameraView(
                                modelAsset: modelAsset,
                                title: title,
                                source: source,
                              )
                            : _StillPreview(
                                imageAsset: imageAsset,
                                title: title,
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  _ArHint(supportsAr: _supportsAr),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ArCameraView extends StatefulWidget {
  const _ArCameraView({
    required this.modelAsset,
    required this.title,
    this.source = 'asset',
  });

  final String modelAsset;
  final String title;
  final String source;

  @override
  State<_ArCameraView> createState() => _ArCameraViewState();
}

class _ArCameraViewState extends State<_ArCameraView> {
  ARSessionManager? _sessionManager;
  ARObjectManager? _objectManager;
  ARAnchorManager? _anchorManager;

  final List<ARNode> _nodes = <ARNode>[];
  final List<ARAnchor> _anchors = <ARAnchor>[];

  String _status = 'Move your phone slowly to scan the floor.';

  void _onViewCreated(
    ARSessionManager sessionManager,
    ARObjectManager objectManager,
    ARAnchorManager anchorManager,
    /*locationManager*/ dynamic locationManager,
  ) {
    _sessionManager = sessionManager;
    _objectManager = objectManager;
    _anchorManager = anchorManager;

    sessionManager.onInitialize(
      showFeaturePoints: false,
      showPlanes: true,
      showWorldOrigin: false,
    );
    objectManager.onInitialize();

    sessionManager.onPlaneOrPointTap = _onPlaneOrPointTapped;
  }

  Future<void> _onPlaneOrPointTapped(
    List<ARHitTestResult> hitTestResults,
  ) async {
    final planeHits = hitTestResults
        .where((r) => r.type == ARHitTestResultType.plane)
        .toList();
    if (planeHits.isEmpty) {
      if (!mounted) return;
      setState(() {
        _status = 'No plane hit. Move your phone to detect a surface.';
      });
      return;
    }
    final hit = planeHits.first;
    final anchor = ARPlaneAnchor(transformation: hit.worldTransform);
    final didAddAnchor = await _anchorManager?.addAnchor(anchor);
    if (didAddAnchor != true) {
      if (!mounted) return;
      setState(() => _status = 'Could not create an anchor.');
      return;
    }
    _anchors.add(anchor);

    final isFile = widget.source == 'file' ||
        widget.modelAsset.startsWith('/') ||
        widget.modelAsset.startsWith('file:');
    final node = ARNode(
      type: isFile ? NodeType.fileSystemAppFolderGLB : NodeType.localGLB,
      uri: widget.modelAsset,
      scale: Vector3(1.0, 1.0, 1.0),
      position: Vector3(0.0, 0.0, 0.0),
      rotation: Vector4(1.0, 0.0, 0.0, 0.0),
    );
    final didAddNode = await _objectManager?.addNode(node, planeAnchor: anchor);
    if (didAddNode == true) {
      _nodes.add(node);
      if (!mounted) return;
      setState(() => _status = 'Plant placed. Walk around to check it.');
    } else {
      if (!mounted) return;
      setState(() => _status = 'Adding the plant failed.');
    }
  }

  Future<void> _removeAll() async {
    for (final node in _nodes) {
      await _objectManager?.removeNode(node);
    }
    _nodes.clear();
    for (final anchor in _anchors) {
      await _anchorManager?.removeAnchor(anchor);
    }
    _anchors.clear();
    if (!mounted) return;
    setState(() => _status = 'Removed. Tap a surface to place again.');
  }

  @override
  void dispose() {
    _sessionManager?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        ARView(
          onARViewCreated: _onViewCreated,
          planeDetectionConfig: PlaneDetectionConfig.horizontalAndVertical,
        ),
        Positioned(
          left: 12,
          right: 12,
          top: 12,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Text(
                _status,
                style: SpTypography.labelSm.copyWith(color: Colors.white),
              ),
            ),
          ),
        ),
        Positioned(
          left: 16,
          right: 16,
          bottom: 16,
          child: Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: null,
                  icon: const Icon(Icons.touch_app_rounded),
                  label: const Text('Tap a surface to place'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _removeAll,
                  icon: const Icon(Icons.delete_outline_rounded),
                  label: const Text('Remove'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StillPreview extends StatelessWidget {
  const _StillPreview({required this.imageAsset, required this.title});

  final String? imageAsset;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        if (imageAsset != null)
          Image.asset(
            imageAsset!,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const ColoredBox(
              color: SpColors.surfaceContainerLow,
            ),
          )
        else
          const ColoredBox(color: SpColors.surfaceContainerLow),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[Colors.transparent, Color(0xB3000000)],
              stops: <double>[0.45, 1],
            ),
          ),
        ),
        Positioned(
          left: 20,
          right: 20,
          bottom: 20,
          child: Row(
            children: [
              const Icon(
                Icons.view_in_ar_rounded,
                color: SpColors.onPrimary,
                size: 26,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '$title is ready for AR on a phone.',
                  style: SpTypography.labelLg.copyWith(
                    color: SpColors.onPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ArHint extends StatelessWidget {
  const _ArHint({required this.supportsAr});

  final bool supportsAr;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: SpColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: SpColors.hairline),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: const BoxDecoration(
              color: SpColors.primaryFixed,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.center_focus_strong_rounded,
              size: 19,
              color: SpColors.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  supportsAr
                      ? 'Place the plant in your room'
                      : 'Open this screen on a phone',
                  style: SpTypography.labelLg.copyWith(
                    color: SpColors.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  supportsAr
                      ? 'Tap a detected surface to place the plant. Walk around '
                          'it to check the size and light.'
                      : 'Camera AR needs a physical Android or iOS device.',
                  style: SpTypography.labelSm.copyWith(
                    color: SpColors.onSurfaceVariant,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}