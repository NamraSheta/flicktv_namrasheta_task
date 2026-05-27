abstract class OnboardingEvent {
  const OnboardingEvent();
}

class StartOnboarding extends OnboardingEvent {
  const StartOnboarding();
}

class StartLogoTransition extends OnboardingEvent {
  const StartLogoTransition();
}

class ShowFeatures extends OnboardingEvent {
  const ShowFeatures();
}

class SetReady extends OnboardingEvent {
  const SetReady();
}
