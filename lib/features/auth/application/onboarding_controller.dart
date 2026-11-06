import 'package:flutter_riverpod/flutter_riverpod.dart';

const int kOnboardingPageCount = 3;

class OnboardingState {
  const OnboardingState({this.page = 0});

  final int page;

  bool get isFirstPage => page == 0;
  bool get isLastPage => page == kOnboardingPageCount - 1;

  OnboardingState copyWith({int? page}) =>
      OnboardingState(page: page ?? this.page);
}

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

final onboardingControllerProvider =
    NotifierProvider<OnboardingController, OnboardingState>(
        OnboardingController.new);
