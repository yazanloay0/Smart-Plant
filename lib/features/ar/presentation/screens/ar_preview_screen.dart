import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

import '../../../../core/perf/sp_frame_meter.dart';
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

  final List<_PlacedEntry> _history = <_PlacedEntry>[];
  final List<_PlacedEntry> _redoStack = <_PlacedEntry>[];

  String _status = 'Move your phone slowly to scan the floor.';
  String _trackingState = 'Initializing';
  double _planeAlpha = 0.6;
  double _planeRange = 5.0;
  double _modelScale = 1.0;
  bool _showMeter = SpPerfConfig.enabled;

  /// Built once: rebuilding the camera platform view while someone drags a
  /// slider is what makes AR feel heavy, so the widget stays identical.
  late final Widget _arView = ARView(
    onARViewCreated: _onViewCreated,
    planeDetectionConfig: PlaneDetectionConfig.horizontalAndVertical,
  );

  bool get _trackingReady => _trackingState.startsWith('TRACKING');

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
      showFeaturePoints: true,
      showPlanes: true,
      showWorldOrigin: false,
    );
    sessionManager.setPlaneAlpha(_planeAlpha);
    sessionManager.setPlaneRange(_planeRange);
    sessionManager.onTrackingStateChanged = (state, reason) {
      if (!mounted) return;
      setState(
          () => _trackingState = reason == 'NONE' ? state : '$state ($reason)');
    };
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
      scale: Vector3(_modelScale, _modelScale, _modelScale),
      position: Vector3(0.0, 0.0, 0.0),
      rotation: Vector4(1.0, 0.0, 0.0, 0.0),
    );
    final didAddNode = await _objectManager?.addNode(node, planeAnchor: anchor);
    if (didAddNode == true) {
      _nodes.add(node);
      _history.add(_PlacedEntry(
          node: node, anchor: anchor, transform: hit.worldTransform));
      _redoStack.clear();
      HapticFeedback.lightImpact();
      if (!mounted) return;
      setState(
          () => _status = 'Placed. Use the Size slider to match your room.');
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
    _history.clear();
    _redoStack.clear();
    HapticFeedback.mediumImpact();
    if (!mounted) return;
    setState(() => _status = 'Cleared. Tap a surface to place again.');
  }

  Future<void> _undo() async {
    if (_history.isEmpty) return;
    final entry = _history.removeLast();
    await _objectManager?.removeNode(entry.node);
    await _anchorManager?.removeAnchor(entry.anchor);
    _nodes.remove(entry.node);
    _anchors.remove(entry.anchor);
    _redoStack.add(entry);
    HapticFeedback.selectionClick();
    if (!mounted) return;
    setState(() => _status = 'Undo.');
  }

  Future<void> _redo() async {
    if (_redoStack.isEmpty) return;
    final entry = _redoStack.removeLast();
    final anchor = ARPlaneAnchor(transformation: entry.transform);
    final didAddAnchor = await _anchorManager?.addAnchor(anchor);
    if (didAddAnchor != true) return;
    final didAddNode =
        await _objectManager?.addNode(entry.node, planeAnchor: anchor);
    if (didAddNode == true) {
      _anchors.add(anchor);
      _nodes.add(entry.node);
      _history.add(_PlacedEntry(
          node: entry.node, anchor: anchor, transform: entry.transform));
      HapticFeedback.selectionClick();
      if (!mounted) return;
      setState(() => _status = 'Redo.');
    }
  }

  void _updateModelScale(double value) {
    _modelScale = value;
    for (final node in _nodes) {
      node.scale = Vector3(value, value, value);
    }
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
        RepaintBoundary(child: _arView),
        RepaintBoundary(
          child: Stack(
            fit: StackFit.expand,
            children: [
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
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          margin: const EdgeInsets.only(top: 5),
                          decoration: BoxDecoration(
                            color: _trackingReady
                                ? const Color(0xFF6BE39C)
                                : const Color(0xFFFFC66B),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _status,
                                style: SpTypography.labelSm
                                    .copyWith(color: Colors.white),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                _trackingReady
                                    ? 'Surface locked. Tap the floor to place.'
                                    : 'Tracking: $_trackingState',
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (_nodes.isNotEmpty)
                          Container(
                            margin: const EdgeInsets.only(left: 8),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '${_nodes.length}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        IconButton(
                          tooltip: _showMeter
                              ? 'Hide performance metrics'
                              : 'Show performance metrics',
                          onPressed: () =>
                              setState(() => _showMeter = !_showMeter),
                          icon: Icon(
                            Icons.speed_rounded,
                            size: 17,
                            color: _showMeter
                                ? const Color(0xFF6BE39C)
                                : Colors.white70,
                          ),
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                          constraints:
                              const BoxConstraints(minWidth: 28, minHeight: 28),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (_showMeter)
                Positioned(
                  right: 12,
                  top: 104,
                  child: SpFrameMeter(
                    expanded: true,
                    onClose: () => setState(() => _showMeter = false),
                  ),
                ),
              Positioned(
                left: 16,
                right: 16,
                bottom: 92,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(14, 4, 14, 4),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _ArSliderRow(
                        icon: Icons.layers_rounded,
                        label: 'Scan',
                        initialValue: _planeAlpha,
                        min: 0.0,
                        max: 1.0,
                        display: (value) => value.toStringAsFixed(2),
                        onChanged: (value) {
                          _planeAlpha = value;
                          _sessionManager?.setPlaneAlpha(value);
                        },
                      ),
                      Divider(
                        height: 1,
                        thickness: 1,
                        color: Colors.white.withValues(alpha: 0.12),
                      ),
                      _ArSliderRow(
                        icon: Icons.radar_rounded,
                        label: 'Range',
                        initialValue: _planeRange,
                        min: 1.0,
                        max: 10.0,
                        display: (value) => '${value.toStringAsFixed(1)}m',
                        onChanged: (value) {
                          _planeRange = value;
                          _sessionManager?.setPlaneRange(value);
                        },
                      ),
                      Divider(
                        height: 1,
                        thickness: 1,
                        color: Colors.white.withValues(alpha: 0.12),
                      ),
                      _ArSliderRow(
                        icon: Icons.open_in_full_rounded,
                        label: 'Size',
                        initialValue: _modelScale,
                        min: 0.3,
                        max: 2.0,
                        display: (value) => '${value.toStringAsFixed(2)}x',
                        onChanged: _updateModelScale,
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: 16,
                right: 16,
                bottom: 16,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _ArActionButton(
                          icon: Icons.undo_rounded,
                          label: 'Undo',
                          enabled: _history.isNotEmpty,
                          onTap: _undo,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _ArActionButton(
                          icon: Icons.redo_rounded,
                          label: 'Redo',
                          enabled: _redoStack.isNotEmpty,
                          onTap: _redo,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _ArActionButton(
                          icon: Icons.delete_outline_rounded,
                          label: 'Clear',
                          enabled: _nodes.isNotEmpty,
                          onTap: _removeAll,
                          danger: true,
                        ),
                      ),
                    ],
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

class _ArSliderRow extends StatefulWidget {
  const _ArSliderRow({
    required this.icon,
    required this.label,
    required this.initialValue,
    required this.min,
    required this.max,
    required this.display,
    required this.onChanged,
  });

  final IconData icon;
  final String label;
  final double initialValue;
  final double min;
  final double max;
  final String Function(double value) display;
  final ValueChanged<double> onChanged;

  @override
  State<_ArSliderRow> createState() => _ArSliderRowState();
}

class _ArSliderRowState extends State<_ArSliderRow> {
  late double _value = widget.initialValue;
  late String _readout = widget.display(widget.initialValue);

  void _change(double value) {
    setState(() {
      _value = value;
      _readout = widget.display(value);
    });
    widget.onChanged(value);
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(widget.icon, color: Colors.white70, size: 17),
        const SizedBox(width: 8),
        SizedBox(
          width: 34,
          child: Text(
            widget.label,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Expanded(
          child: SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 2,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
              activeTrackColor: const Color(0xFF4FA8FF),
              inactiveTrackColor: Colors.white.withValues(alpha: 0.22),
              thumbColor: Colors.white,
              overlayColor: Colors.white.withValues(alpha: 0.12),
            ),
            child: Slider(
              value: _value,
              min: widget.min,
              max: widget.max,
              onChanged: _change,
            ),
          ),
        ),
        SizedBox(
          width: 42,
          child: Text(
            _readout,
            textAlign: TextAlign.right,
            style: const TextStyle(color: Colors.white, fontSize: 11),
          ),
        ),
      ],
    );
  }
}

class _PlacedEntry {
  _PlacedEntry(
      {required this.node, required this.anchor, required this.transform});
  final ARNode node;
  final ARAnchor anchor;
  final Matrix4 transform;
}

class _ArActionButton extends StatelessWidget {
  const _ArActionButton({
    required this.icon,
    required this.label,
    required this.enabled,
    required this.onTap,
    this.danger = false,
  });

  final IconData icon;
  final String label;
  final bool enabled;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final Color fg = enabled
        ? (danger ? const Color(0xFFFF6B6B) : Colors.white)
        : Colors.white.withValues(alpha: 0.35);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: enabled ? onTap : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: fg, size: 22),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  color: fg,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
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
                      ? 'Tap a detected surface to place the plant. Scan sets the '
                          'blue surface strength, Range limits its distance, and '
                          'Size matches the plant to your room.'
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
