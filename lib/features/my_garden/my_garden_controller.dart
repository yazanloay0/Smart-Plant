import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/models/plant_care.dart';
import '../../core/session/session_provider.dart';

enum GardenEventKind { watered, diagnosis, note }

/// One line in a plant's history.
class GardenEvent {
  const GardenEvent({
    required this.date,
    required this.kind,
    this.text,
  });

  final DateTime date;
  final GardenEventKind kind;
  final String? text;
}

class GardenPlant {
  const GardenPlant({
    required this.id,
    required this.name,
    required this.icon,
    required this.light,
    required this.color,
    this.type,
    this.waterEveryDays,
    this.lastWatered,
    this.imageAsset,
    this.history = const [],
  });

  final String id;
  final String name;

  /// Common or scientific name. Null when the user left it empty.
  final String? type;
  final IconData icon;
  final PlantLight light;
  final Color color;
  final String? imageAsset;

  /// Watering interval; null when no schedule is set yet.
  final int? waterEveryDays;
  final DateTime? lastWatered;

  /// Newest first.
  final List<GardenEvent> history;

  /// Days until the next watering (negative = overdue); null if no schedule.
  int? waterInDays([DateTime? now]) {
    final every = waterEveryDays;
    if (every == null) return null;
    final last = lastWatered;
    if (last == null) return 0;
    return every - daysBetween(last, now ?? DateTime.now());
  }

  GardenPlant copyWith({
    int? waterEveryDays,
    DateTime? lastWatered,
    List<GardenEvent>? history,
  }) =>
      GardenPlant(
        id: id,
        name: name,
        type: type,
        icon: icon,
        light: light,
        color: color,
        imageAsset: imageAsset,
        waterEveryDays: waterEveryDays ?? this.waterEveryDays,
        lastWatered: lastWatered ?? this.lastWatered,
        history: history ?? this.history,
      );
}

class GardenController extends Notifier<List<GardenPlant>> {
  int _nextId = 4;

  /// True once the plants came from the server (/garden). Signed out, or
  /// with the server down, the sample garden below shows.
  bool fromServer = false;

  String? get _token => ref.read(sessionProvider).token;
  bool get _online => fromServer && _token != null;

  Future<void> load() async {
    final token = _token;
    if (token == null) return;
    try {
      final rows = await apiSend('GET', '/garden', token: token) as List;
      fromServer = true;
      state = [for (final r in rows) _fromJson(r as Map<String, dynamic>)];
    } on ApiException catch (e) {
      debugPrint('Garden: using sample plants (${e.code}).');
    }
  }

  /// Saves one change on the server and puts its answer in the list; if it
  /// fails, reloads so the screen matches the database.
  Future<void> _save(
    String method,
    String path, [
    Map<String, dynamic>? body,
  ]) async {
    if (!_online) return;
    try {
      final r = await apiSend(method, path, token: _token, body: body);
      if (r is Map<String, dynamic> && r['id'] != null) {
        final p = _fromJson(r);
        state = [for (final x in state) x.id == p.id ? p : x];
      }
    } on ApiException catch (e) {
      debugPrint('Garden: save failed (${e.code}), reloading.');
      await load();
    }
  }

  static GardenPlant _fromJson(Map<String, dynamic> j) {
    final light =
        PlantLight.values.where((l) => l.name == j['light']).firstOrNull ??
            PlantLight.unknown;
    DateTime? time(Object? v) =>
        v == null ? null : DateTime.parse(v as String).toLocal();
    return GardenPlant(
      id: j['id'] as String,
      name: j['name'] as String,
      type: j['type'] as String?,
      icon: switch (light) {
        PlantLight.low => Icons.grass_rounded,
        PlantLight.bright => Icons.wb_sunny_outlined,
        PlantLight.medium => Icons.local_florist_rounded,
        _ => Icons.spa_rounded,
      },
      light: light,
      color: const Color(0xFFE0EEDB),
      imageAsset: j['imagePath'] as String?,
      waterEveryDays: (j['waterEveryDays'] as num?)?.toInt(),
      lastWatered: time(j['lastWatered']),
      history: [
        for (final e in (j['history'] as List).cast<Map<String, dynamic>>())
          GardenEvent(
            date: time(e['date'])!,
            kind: GardenEventKind.values.byName(e['kind'] as String),
            text: e['body'] as String?,
          ),
      ],
    );
  }

  @override
  List<GardenPlant> build() {
    ref.listen<Session>(sessionProvider, (prev, next) {
      if (prev?.token != next.token) {
        if (next.token == null) {
          fromServer = false;
          state = const [];
          return;
        }
        load();
      }
    });
    Future.microtask(load);
    // A visitor (not signed in) has nothing yet.
    return <GardenPlant>[];
  }

  GardenPlant? byId(String id) {
    for (final p in state) {
      if (p.id == id) return p;
    }
    return null;
  }

  void addPlant({
    required String name,
    required String type,
    int? waterEveryDays,
    PlantLight light = PlantLight.unknown,
    String? imageAsset,

    /// Care tips from the photo check, saved in the plant's history.
    String? note,
  }) {
    final cleanName = name.trim();
    final cleanType = type.trim();
    if (cleanName.isEmpty) return;

    if (_online) {
      apiSend('POST', '/garden', token: _token, body: {
        'name': cleanName,
        'type': cleanType,
        'waterEveryDays': waterEveryDays,
        if (light != PlantLight.unknown) 'light': light.name,
        if (imageAsset != null && !imageAsset.startsWith('upload:'))
          'imagePath': imageAsset,
      }).then((r) async {
        var plant = _fromJson(r as Map<String, dynamic>);
        state = [...state, plant];
        if (note != null && note.trim().isNotEmpty) {
          final withNote = await apiSend('POST', '/garden/${plant.id}/events',
              token: _token, body: {'kind': 'note', 'body': note.trim()});
          plant = _fromJson(withNote as Map<String, dynamic>);
          state = [
            for (final p in state)
              if (p.id == plant.id) plant else p,
          ];
        }
      }).catchError((Object e) {
        debugPrint('Garden: add failed ($e).');
      });
      return;
    }

    state = [
      ...state,
      GardenPlant(
        id: 'g${_nextId++}',
        name: cleanName,
        type: cleanType.isEmpty ? null : cleanType,
        icon: Icons.eco_rounded,
        light: light,
        color: const Color(0xFFE0EEDB),
        imageAsset: imageAsset,
        waterEveryDays: waterEveryDays,
        lastWatered: waterEveryDays == null ? null : DateTime.now(),
      ),
    ];
  }

  void removePlant(String id) {
    state = [
      for (final p in state)
        if (p.id != id) p,
    ];
    _save('DELETE', '/garden/$id');
  }

  void _update(String id, GardenPlant Function(GardenPlant) change) {
    state = [
      for (final p in state)
        if (p.id == id) change(p) else p,
    ];
  }

  void water(String id) {
    _save('POST', '/garden/$id/water');
    final now = DateTime.now();
    _update(
      id,
      (p) => p.copyWith(
        lastWatered: now,
        history: [
          GardenEvent(date: now, kind: GardenEventKind.watered),
          ...p.history,
        ],
      ),
    );
  }

  /// Takes back the last "watered" (a tap by mistake): removes that event
  /// and puts the last watering back to [previous].
  void undoWater(String id, DateTime? previous) {
    _save('POST', '/garden/$id/unwater',
        {'previous': previous?.toUtc().toIso8601String()});
    _undoLocal(id, previous);
  }

  void _undoLocal(String id, DateTime? previous) => _update(id, (p) {
        final i =
            p.history.indexWhere((e) => e.kind == GardenEventKind.watered);
        final history = [...p.history];
        if (i >= 0) history.removeAt(i);
        return GardenPlant(
          id: p.id,
          name: p.name,
          icon: p.icon,
          light: p.light,
          color: p.color,
          type: p.type,
          waterEveryDays: p.waterEveryDays,
          lastWatered: previous,
          imageAsset: p.imageAsset,
          history: history,
        );
      });

  void setWaterEvery(String id, int days) {
    _update(id, (p) => p.copyWith(waterEveryDays: days.clamp(1, 60)));
    _save('PATCH', '/garden/$id', {'waterEveryDays': days.clamp(1, 60)});
  }

  void addEvent(String id, GardenEventKind kind, String text) {
    if (kind != GardenEventKind.watered) {
      _save('POST', '/garden/$id/events', {'kind': kind.name, 'body': text});
    }
    _update(
      id,
      (p) => p.copyWith(
        history: [
          GardenEvent(date: DateTime.now(), kind: kind, text: text),
          ...p.history,
        ],
      ),
    );
  }
}

final gardenProvider =
    NotifierProvider<GardenController, List<GardenPlant>>(GardenController.new);
