import 'package:flutter/widgets.dart';

import '../../l10n/generated/app_localizations.dart';

/// How much light a plant wants.
enum PlantLight { low, medium, indirect, bright, unknown }

/// How easy a plant is to keep alive.
enum PlantDifficulty { easy, moderate, expert }

extension PlantLightLabel on PlantLight {
  String label(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return switch (this) {
      PlantLight.low => l10n.lightLow,
      PlantLight.medium => l10n.gardenLightMedium,
      PlantLight.indirect => l10n.gardenLightIndirect,
      PlantLight.bright => l10n.lightBright,
      PlantLight.unknown => l10n.gardenLightUnknown,
    };
  }
}

extension PlantDifficultyLabel on PlantDifficulty {
  String label(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return switch (this) {
      PlantDifficulty.easy => l10n.difficultyEasy,
      PlantDifficulty.moderate => l10n.difficultyModerate,
      PlantDifficulty.expert => l10n.difficultyExpert,
    };
  }
}

/// Whole days between two dates, ignoring the time of day.
int daysBetween(DateTime from, DateTime to) {
  final a = DateTime(from.year, from.month, from.day);
  final b = DateTime(to.year, to.month, to.day);
  return b.difference(a).inDays;
}
