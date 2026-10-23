import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Number of pages in the welcome carousel (the 3 stepper dots in the design).
const int kOnboardingPageCount = 3;

/// Immutable UI state for the welcome / onboarding flow.
///
/// Deliberately hand-rolled (no freezed) so the welcome slice runs without
/// build_runner. When the full app scaffolds and freezed lands, migrate this
/// to a `@freezed` class - the public API below stays identical.
class OnboardingState {
  const OnboardingState({this.page = 0});

  /// Zero-based index of the currently visible onboarding page.
  final int page;

  bool get isFirstPage => page == 0;
  bool get isLastPage => page == kOnboardingPageCount - 1;

  OnboardingState copyWith({int? page}) => OnboardingState(page: page ?? this.page);
}

/// Controller for the welcome carousel (application layer of the `auth` module).
///
/// The [PageView] in the presentation layer reports swipes here via
/// [onPageChanged]; dot taps report here too and the screen listens to the
/// provider to animate the [PageController]. Single source of truth.
class OnboardingController extends Notifier<OnboardingState> {
  @override
  OnboardingState build() => const OnboardingState();

  void onPageChanged(int page) {
    final clamped = page < 0
        ? 0
        : (page > kOnboardingPageCount - 1 ? kOnboardingPageCount - 1 : page);
    if (clamped != state.page) {
      state = state.copyWith(page: clamped);
    }
  }

  void nextPage() => onPageChanged(state.page + 1);

  void previousPage() => onPageChanged(state.page - 1);
}

/// camelCase + `Provider` suffix - naming enforced by CI lint per blueprint.
final onboardingControllerProvider =
    NotifierProvider<OnboardingController, OnboardingState>(OnboardingController.new);
