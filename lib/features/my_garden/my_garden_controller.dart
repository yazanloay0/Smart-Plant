import 'package:flutter/material.dart';

class GardenPlant {
  final String name;
  final String subtitle;
  final IconData icon;
  final String water;
  final String light;
  final Color color;

  const GardenPlant({
    required this.name,
    required this.subtitle,
    required this.icon,
    required this.water,
    required this.light,
    required this.color,
  });
}

class MyGardenController extends ChangeNotifier {
  final List<GardenPlant> _plants = [
    const GardenPlant(
      name: 'Monstera',
      subtitle: 'Swiss Cheese Plant',
      icon: Icons.spa_rounded,
      water: 'Water in 2 days',
      light: 'Indirect light',
      color: Color(0xFFE0EEDB),
    ),
    const GardenPlant(
      name: 'Snake Plant',
      subtitle: 'Sansevieria',
      icon: Icons.grass_rounded,
      water: 'Water in 5 days',
      light: 'Low to bright light',
      color: Color(0xFFF3E8CF),
    ),
    const GardenPlant(
      name: 'Peace Lily',
      subtitle: 'Spathiphyllum',
      icon: Icons.local_florist_rounded,
      water: 'Water tomorrow',
      light: 'Medium light',
      color: Color(0xFFE9E2F5),
    ),
  ];

  List<GardenPlant> get plants => List.unmodifiable(_plants);

  int get plantCount => _plants.length;

  void addPlant({
    required String name,
    required String type,
  }) {
    final cleanName = name.trim();
    final cleanType = type.trim();

    if (cleanName.isEmpty) return;

    _plants.add(
      GardenPlant(
        name: cleanName,
        subtitle: cleanType.isEmpty ? 'My plant' : cleanType,
        icon: Icons.eco_rounded,
        water: 'Set watering schedule',
        light: 'Add light requirements',
        color: const Color(0xFFE0EEDB),
      ),
    );

    notifyListeners();
  }

  void removePlant(int index) {
    if (index < 0 || index >= _plants.length) return;

    _plants.removeAt(index);
    notifyListeners();
  }
}
