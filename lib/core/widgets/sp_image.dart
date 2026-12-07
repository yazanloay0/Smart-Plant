import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show SynchronousFuture;

import 'package:flutter/material.dart';

import '../api/api_client.dart';

/// Pictures picked on the device (product photos) live here until the
/// backend can store them. Their "path" looks like `upload:3`.
final Map<String, Uint8List> _uploads = {};

/// Keeps [bytes] and returns a path that [spImage] can show.
String registerUpload(Uint8List bytes) {
  final path = 'upload:${_uploads.length + 1}';
  _uploads[path] = bytes;
  return path;
}

/// Image for a bundled asset, a picture picked on this device, or a photo
/// stored on the backend.
Image spImage(
  String path, {
  BoxFit? fit,
  double? width,
  double? height,
  ImageErrorWidgetBuilder? errorBuilder,
}) {
  final bytes = _uploads[path];
  if (bytes != null) {
    return Image.memory(
      bytes,
      fit: fit,
      width: width,
      height: height,
      errorBuilder: errorBuilder,
    );
  }
  // No photo yet ('icon:spray'): a tile with a matching icon.
  if (path.startsWith('icon:')) {
    final icon = switch (path.substring(5)) {
      'spray' => Icons.sanitizer_outlined,
      'powder' => Icons.grain,
      'trap' => Icons.pest_control_outlined,
      'bottle' => Icons.water_drop_outlined,
      'kit' => Icons.medical_services_outlined,
      'plant' => Icons.local_florist_outlined,
      'tree' => Icons.park_outlined,
      'seed' => Icons.grain,
      'pot' => Icons.yard_outlined,
      'tool' => Icons.handyman_outlined,
      'bag' => Icons.compost,
      _ => Icons.healing_outlined,
    };
    return Image(
      image: _IconImage(icon),
      fit: fit,
      width: width,
      height: height,
      errorBuilder: errorBuilder,
    );
  }
  // Photos stored on the backend ('/uploads/...') or anywhere on the web.
  if (path.startsWith('/uploads/') || path.startsWith('http')) {
    return Image.network(
      path.startsWith('http') ? path : '$kApiBase$path',
      fit: fit,
      width: width,
      height: height,
      errorBuilder: errorBuilder,
    );
  }
  return Image.asset(
    path,
    fit: fit,
    width: width,
    height: height,
    errorBuilder: errorBuilder,
  );
}

/// Paints [icon] on a soft green square, as an image, so every place that
/// shows product photos (cards, carts, orders) can show it the same way.
class _IconImage extends ImageProvider<_IconImage> {
  const _IconImage(this.icon);

  final IconData icon;

  @override
  Future<_IconImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture<_IconImage>(this);

  @override
  ImageStreamCompleter loadImage(_IconImage key, ImageDecoderCallback decode) =>
      OneFrameImageStreamCompleter(_draw());

  Future<ImageInfo> _draw() async {
    const size = 256.0;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, size, size),
      Paint()..color = const Color(0xFFE6EFE3),
    );
    final text = TextPainter(textDirection: TextDirection.ltr)
      ..text = TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontSize: 120,
          fontFamily: icon.fontFamily,
          package: icon.fontPackage,
          color: const Color(0xFF2F6B3F),
        ),
      )
      ..layout();
    text.paint(
      canvas,
      Offset((size - text.width) / 2, (size - text.height) / 2),
    );
    final image =
        await recorder.endRecording().toImage(size.toInt(), size.toInt());
    return ImageInfo(image: image);
  }

  @override
  bool operator ==(Object other) => other is _IconImage && other.icon == icon;

  @override
  int get hashCode => icon.hashCode;
}
