import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/plant_care.dart';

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

  // TODO(data layer): load the user's plants from the backend.
  @override
  List<GardenPlant> build() {
    final now = DateTime.now();
    DateTime ago(int days) => now.subtract(Duration(days: days));
    return [
      GardenPlant(
        id: 'g1',
        name: 'Monstera',
        type: 'Swiss Cheese Plant',
        icon: Icons.spa_rounded,
        light: PlantLight.indirect,
        color: const Color(0xFFE0EEDB),
        // monty_deliciosa.jpg is actually an olive photo, so the card shows
        // the plant icon until a real Monstera photo is added.
        waterEveryDays: 7,
        lastWatered: ago(5),
        history: [
          GardenEvent(date: ago(5), kind: GardenEventKind.watered),
          GardenEvent(date: ago(12), kind: GardenEventKind.watered),
        ],
      ),
      GardenPlant(
        id: 'g2',
        name: 'Snake Plant',
        type: 'Sansevieria',
        icon: Icons.grass_rounded,
        light: PlantLight.low,
        color: const Color(0xFFF3E8CF),
        imageAsset: 'assets/images/snake_plant_laurentii.jpg',
        waterEveryDays: 14,
        lastWatered: ago(9),
        history: [GardenEvent(date: ago(9), kind: GardenEventKind.watered)],
      ),
      GardenPlant(
        id: 'g3',
        name: 'Peace Lily',
        type: 'Spathiphyllum',
        icon: Icons.local_florist_rounded,
        light: PlantLight.medium,
        color: const Color(0xFFEDE3CF),
        imageAsset: 'assets/images/store_peace_lily.jpg',
        waterEveryDays: 5,
        lastWatered: ago(6),
        history: [GardenEvent(date: ago(6), kind: GardenEventKind.watered)],
      ),
    ];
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
  }) {
    final cleanName = name.trim();
    final cleanType = type.trim();
    if (cleanName.isEmpty) return;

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

  void removePlant(String id) => state = [
        for (final p in state)
          if (p.id != id) p,
      ];

  void _update(String id, GardenPlant Function(GardenPlant) change) {
    state = [
      for (final p in state)
        if (p.id == id) change(p) else p,
    ];
  }

  void water(String id) {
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

  void setWaterEvery(String id, int days) =>
      _update(id, (p) => p.copyWith(waterEveryDays: days.clamp(1, 60)));

  void addEvent(String id, GardenEventKind kind, String text) {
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
