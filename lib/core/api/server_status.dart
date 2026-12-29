import 'package:flutter/foundation.dart';

enum ServerTrouble { loading, saving }

/// Null while everything loaded and saved.
final ValueNotifier<ServerTrouble?> serverTrouble = ValueNotifier(null);

/// Addresses that could not be loaded; each leaves when it loads again.
final Set<String> _failedReads = {};
bool _unsaved = false;

void _show() => serverTrouble.value = _unsaved
    ? ServerTrouble.saving
    : (_failedReads.isEmpty ? null : ServerTrouble.loading);

void noteRead(String path, int? status) {
  final down = status == null || status >= 500;
  if (down ? _failedReads.add(path) : _failedReads.remove(path)) _show();
}

/// A change already shown on the screen was not saved.
void noteUnsaved() {
  _unsaved = true;
  _show();
}

void clearServerTrouble() {
  _unsaved = false;
  _failedReads.clear();
  _show();
}
