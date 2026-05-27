import 'dart:async';
import '../../domain/usecases/get_onboarding_features.dart';
import 'onboarding_event.dart';
import 'onboarding_state.dart';

class OnboardingBloc {
  final GetOnboardingFeatures _getOnboardingFeatures;
  
  // StreamController to output states
  final StreamController<OnboardingState> _stateController = StreamController<OnboardingState>.broadcast();
  
  // Track current state
  OnboardingState _currentState = const OnboardingInitial();

  // Reference timers to clean up on dispose
  Timer? _introTimer;
  Timer? _transitionTimer;
  Timer? _featuresTimer;

  OnboardingBloc({
    required GetOnboardingFeatures getOnboardingFeatures,
  }) : _getOnboardingFeatures = getOnboardingFeatures {
    _stateController.add(_currentState);
  }

  // Expose stream of states
  Stream<OnboardingState> get state => _stateController.stream;

  // Expose current state value
  OnboardingState get currentState => _currentState;

  // Dispatch events
  void add(OnboardingEvent event) {
    if (event is StartOnboarding) {
      _emit(const OnboardingIntro());
      
      // Step 1: Wallet logo sits in center and bounces for 1.0 second
      _introTimer?.cancel();
      _introTimer = Timer(const Duration(milliseconds: 1000), () {
        _emit(const OnboardingIntroText());
        
        // Step 2: Shift Y and show "blinkit" & "MONEY" text for 1.8 seconds in center area
        _transitionTimer?.cancel();
        _transitionTimer = Timer(const Duration(milliseconds: 1800), () {
          add(const StartLogoTransition());
        });
      });
      
    } else if (event is StartLogoTransition) {
      _emit(const OnboardingTransitioning());
      
      // Step 3: Logo moves to top (animation takes 800ms)
      _featuresTimer?.cancel();
      _featuresTimer = Timer(const Duration(milliseconds: 850), () {
        add(const ShowFeatures());
      });
      
    } else if (event is ShowFeatures) {
      final features = _getOnboardingFeatures();
      _emit(OnboardingFeaturesLoaded(features: features));
      
      // Step 4: Wait for feature cards to animate in staggered (total 1.2s)
      _introTimer?.cancel();
      _introTimer = Timer(const Duration(milliseconds: 1200), () {
        add(const SetReady());
      });
      
    } else if (event is SetReady) {
      final features = _getOnboardingFeatures();
      _emit(OnboardingReady(features: features));
    }
  }

  void _emit(OnboardingState state) {
    _currentState = state;
    if (!_stateController.isClosed) {
      _stateController.add(state);
    }
  }

  // Dispose stream controller and timers to prevent leaks
  void dispose() {
    _introTimer?.cancel();
    _transitionTimer?.cancel();
    _featuresTimer?.cancel();
    _stateController.close();
  }
}
