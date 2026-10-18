import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';

void main() {
  runApp(const ProviderScope(child: SmartPlanetApp()));
}

class SmartPlanetApp extends ConsumerWidget {
  const SmartPlanetApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Smart Planet',
      debugShowCheckedModeBanner: false,
      theme: buildSpTheme(),
      routerConfig: ref.watch(appRouterProvider),
      // Wide-window polish (web/desktop): the screens are designed for a
      // phone canvas, so a maximized browser window would stretch the
      // Scaffold edge-to-edge. `MaterialApp.builder` sits ABOVE the
      // navigator, wrapping EVERY route once — one place, all pages.
      //
      //   ColoredBox  -> tints the gutters the same pale mint as the app
      //                  background (otherwise they'd be default white)
      //   Center      -> centers the phone column horizontally
      //   Constrained -> caps it at 480 px; on real phones (< 480 px) this
      //                  is a no-op, so mobile behavior is untouched
      builder: (context, child) {
        return ColoredBox(
          color: SpColors.surface,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: child,
            ),
          ),
        );
      },
    );
  }
}
