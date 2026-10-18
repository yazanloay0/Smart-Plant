import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router/app_router.dart';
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
    );
  }
}
