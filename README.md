# SmartPlant

SmartPlant is a Flutter app for keeping track of house plants and buying new ones. It has a sign-in/sign-up flow, a home dashboard with sensor readings and care tasks, a store, a plant diagnosis screen, a personal garden and a profile area. The interface works in English and Arabic.

## Requirements

- Flutter 3.35 or newer
- Dart 3.5 or newer

## Running the app

```bash
flutter pub get
flutter run
```

To run a specific platform, use `flutter run -d chrome`, `flutter run -d windows`, `flutter run -d android` or `flutter run -d ios`.

## Tests

```bash
flutter test
flutter analyze
```

## Project layout

```
lib/
  core/          shared theme, routing, localization and widgets
  features/      auth, home, store, garden, AI doctor, profile and admin
  l10n/          English and Arabic translations
assets/images/   plant photos, product images and the logo
test/            widget tests
```

## Notes

- App strings live in `lib/l10n/app_en.arb` and `lib/l10n/app_ar.arb`. Run `flutter gen-l10n` after changing them.
- The store, garden, profile and AI doctor screens use sample data. API calls are marked with `TODO` comments where a backend is still needed.
- The admin area is reachable at `/admin`.
