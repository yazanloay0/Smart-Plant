import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:smart_planet/features/ar/presentation/screens/ar_preview_screen.dart';

void main() {
  testWidgets('shows a still preview when camera AR is unavailable', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;

    try {
      await tester.pumpWidget(
        const MaterialApp(
          home: ArPreviewScreen(
            modelAsset: 'assets/models/monstera_plant.glb',
            title: 'Monstera Deliciosa',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Open this screen on a phone'), findsOneWidget);
      expect(
        find.text('Monstera Deliciosa is ready for AR on a phone.'),
        findsOneWidget,
      );
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });
}
