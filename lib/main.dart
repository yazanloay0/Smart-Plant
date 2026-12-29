import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/perf/sp_frame_meter.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/localization/locale_provider.dart';
import 'core/session/session_provider.dart';
import 'core/widgets/sp_tatreez.dart';
import 'features/auth/presentation/change_password.dart';
import 'features/shell/presentation/server_notice.dart';
import 'features/store/application/store_controller.dart';
import 'l10n/generated/app_localizations.dart';

/// How much larger than the design sizes all text is shown.
const double kTextScale = 1.12;

void main() {
  runApp(const ProviderScope(child: SmartPlanetApp()));
}

class SmartPlanetApp extends ConsumerWidget {
  const SmartPlanetApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentLocale = ref.watch(localeProvider);
    // Product names follow the app's language.
    StoreProduct.lang = currentLocale.languageCode;

    if (ref.watch(sessionRestoreProvider).isLoading) {
      return const ColoredBox(
        color: SpPal.paper,
        child: Center(
          child: SizedBox.square(
            dimension: 28,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: SpPal.green,
            ),
          ),
        ),
      );
    }

    // A Google account with no password must choose one.
    askForMissingPassword(ref);

    return MaterialApp.router(
      title: 'SmartPlanet',
      debugShowCheckedModeBanner: false,
      scrollBehavior: const MaterialScrollBehavior().copyWith(
        dragDevices: {
          PointerDeviceKind.touch,
          PointerDeviceKind.mouse,
          PointerDeviceKind.trackpad,
          PointerDeviceKind.stylus,
        },
      ),
      theme: buildSpTheme(),
      locale: currentLocale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: ref.watch(appRouterProvider),
      builder: (context, child) {
        final media = MediaQuery.of(context);
        final content = MediaQuery(
          data: media.copyWith(
            textScaler:
                TextScaler.linear(media.textScaler.scale(1) * kTextScale),
          ),
          child: ServerNotice(child: child!),
        );
        // `--dart-define=SP_PERF=true` shows live frame metrics on every page.
        if (!SpPerfConfig.enabled) return content;
        return Stack(
          children: [
            content,
            const Positioned(
              top: 8,
              right: 8,
              child: SafeArea(child: SpFrameMeter(expanded: true)),
            ),
          ],
        );
      },
    );
  }
}
