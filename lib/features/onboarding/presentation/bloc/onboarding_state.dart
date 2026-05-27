import '../../domain/entities/feature_entity.dart';

abstract class OnboardingState {
  const OnboardingState();
}

class OnboardingInitial extends OnboardingState {
  const OnboardingInitial();
}

class OnboardingIntro extends OnboardingState {
  const OnboardingIntro();
}

class OnboardingIntroText extends OnboardingState {
  const OnboardingIntroText();
}

class OnboardingTransitioning extends OnboardingState {
  const OnboardingTransitioning();
}

class OnboardingFeaturesLoaded extends OnboardingState {
  final List<FeatureEntity> features;

  const OnboardingFeaturesLoaded({required this.features});
}

class OnboardingReady extends OnboardingState {
  final List<FeatureEntity> features;

  const OnboardingReady({required this.features});
}
