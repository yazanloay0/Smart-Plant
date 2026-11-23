import 'dart:typed_data';

import 'package:flutter/widgets.dart';

/// Pictures picked on the device (product photos) live here until the
/// backend can store them. Their "path" looks like `upload:3`.
final Map<String, Uint8List> _uploads = {};

/// Keeps [bytes] and returns a path that [spImage] can show.
String registerUpload(Uint8List bytes) {
  final path = 'upload:${_uploads.length + 1}';
  _uploads[path] = bytes;
  return path;
}

/// Image for a bundled asset or an uploaded picture.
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
  return Image.asset(
    path,
    fit: fit,
    width: width,
    height: height,
    errorBuilder: errorBuilder,
  );
}
