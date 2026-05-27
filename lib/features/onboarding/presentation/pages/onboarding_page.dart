import 'dart:math';
import 'package:flutter/material.dart';
import '../../../../core/theme/colors.dart';
import '../../domain/usecases/get_onboarding_features.dart';
import '../bloc/onboarding_bloc.dart';
import '../bloc/onboarding_event.dart';
import '../bloc/onboarding_state.dart';
import '../widgets/bottom_controls.dart';
import '../widgets/confetti_shower.dart';
import '../widgets/feature_card.dart';
import '../widgets/wallet_logo.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  late OnboardingBloc _bloc;

  @override
  void initState() {
    super.initState();
    _bloc = OnboardingBloc(
      getOnboardingFeatures: GetOnboardingFeatures(),
    );
    // Trigger initial onboarding event on startup
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _bloc.add(const StartOnboarding());
    });
  }

  @override
  void dispose() {
    _bloc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundEnd,
      body: StreamBuilder<OnboardingState>(
        stream: _bloc.state,
        builder: (context, snapshot) {
          final state = snapshot.data ?? const OnboardingInitial();

          // Calculate animations based on the current 3-stage state flow
          final double logoAlignY = (state is OnboardingInitial || state is OnboardingIntro)
              ? -0.05 // Stage 1: Exact center
              : (state is OnboardingIntroText)
                  ? -0.22 // Stage 2: Mid-center (shifted up to fit text)
                  : -0.72; // Stage 3: Top header area
          
          final double logoScale = (state is OnboardingInitial || state is OnboardingIntro || state is OnboardingIntroText)
              ? 1.15
              : 0.82;

          final bool showText = state is! OnboardingInitial && state is! OnboardingIntro;

          // Confetti runs during Intro, IntroText and Transitioning
          final bool enableConfetti = state is OnboardingIntro || state is OnboardingIntroText || state is OnboardingTransitioning;

          // Show cards when features are loaded or ready
          final bool showFeatureCards = state is OnboardingFeaturesLoaded || state is OnboardingReady;
          final featuresList = (state is OnboardingFeaturesLoaded)
              ? state.features
              : (state is OnboardingReady)
                  ? state.features
                  : const [];

          // Show bottom buttons and gear icon only when OnboardingReady
          final bool isReady = state is OnboardingReady;

          return Stack(
            children: [
              // 1. Sleek Background with radial glow and top-right dotted grid
              const Positioned.fill(
                child: _OnboardingBackground(),
              ),

              // 2. Confetti Particle System
              Positioned.fill(
                child: ConfettiShower(isEnabled: enableConfetti),
              ),

              // 3. Main Onboarding Interactive Content Layout
              Positioned.fill(
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: Stack(
                      children: [
                        // Animated Wallet Logo (Translates from center to top & scales down)
                        AnimatedAlign(
                          duration: const Duration(milliseconds: 800),
                          curve: Curves.easeInOutCubic,
                          alignment: Alignment(0, logoAlignY),
                          child: AnimatedScale(
                            duration: const Duration(milliseconds: 800),
                            curve: Curves.easeInOutCubic,
                            scale: logoScale,
                            child: WalletLogo(
                              showText: showText,
                            ),
                          ),
                        ),

                        // Animated Feature Cards (Slide/Fade in staggered below the top logo)
                        if (showFeatureCards)
                          Positioned(
                            top: 315,
                            left: 0,
                            right: 0,
                            bottom: isReady ? 245 : 20, // Leave space for bottom buttons when ready
                            child: SingleChildScrollView(
                              physics: const BouncingScrollPhysics(),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: List.generate(
                                  featuresList.length,
                                  (index) => FeatureCard(
                                    feature: featuresList[index],
                                    // Stagger card entries by 250ms each
                                    delay: Duration(milliseconds: index * 250),
                                  ),
                                ),
                              ),
                            ),
                          ),

                        // Animated Bottom Action Controls (Add Money, Gift Card, Footer)
                        Align(
                          alignment: Alignment.bottomCenter,
                          child: AnimatedOpacity(
                            duration: const Duration(milliseconds: 500),
                            curve: Curves.easeInOut,
                            opacity: isReady ? 1.0 : 0.0,
                            child: AnimatedSlide(
                              duration: const Duration(milliseconds: 500),
                              curve: Curves.easeOutCubic,
                              offset: isReady ? Offset.zero : const Offset(0.0, 0.25),
                              child: SingleChildScrollView(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    AddMoneyButton(
                                      onPressed: () {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(
                                            content: Text('Add Money clicked'),
                                            behavior: SnackBarBehavior.floating,
                                          ),
                                        );
                                      },
                                    ),
                                    const SizedBox(height: 12),
                                    ClaimGiftCardTile(
                                      onTap: () {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(
                                            content: Text('Claim Gift Card clicked'),
                                            behavior: SnackBarBehavior.floating,
                                          ),
                                        );
                                      },
                                    ),
                                    const SizedBox(height: 16),
                                    // Premium Footer text
                                    const Text(
                                      'Enjoy seamless\none tap payments',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: Color(0xFF333333),
                                        fontSize: 28  ,
                                        fontWeight: FontWeight.w900,
                                        height: 1.15,
                                        letterSpacing:3,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // 4. Header Top Buttons (Overlay outside safe area padding to stick to top margins)
              Positioned(
                top: MediaQuery.of(context).padding.top + 12,
                left: 20,
                right: 20,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Back circular button
                    _HeaderCircleButton(
                      icon: Icons.chevron_left_rounded,
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Back button clicked')),
                        );
                      },
                    ),
                    // Gear circular button (fades in when ready)
                    AnimatedOpacity(
                      duration: const Duration(milliseconds: 500),
                      opacity: isReady ? 1.0 : 0.0,
                      child: IgnorePointer(
                        ignoring: !isReady,
                        child: _HeaderCircleButton(
                          icon: Icons.settings_outlined,
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Settings clicked')),
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// Background layer with subtle radial yellow/green glow and a gold dotted grid on the top-right
class _OnboardingBackground extends StatelessWidget {
  const _OnboardingBackground();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.backgroundStart,
            AppColors.backgroundEnd,
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Stack(
        children: [
          // Top Golden Radial Glow
          Positioned(
            top: -150,
            left: -50,
            right: -50,
            child: Container(
              height: 450,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                // Soft gradient blur
                boxShadow: [
                  BoxShadow(
                    color: AppColors.radialGlowColor,
                    blurRadius: 100,
                    spreadRadius: 80,
                  ),
                ],
              ),
            ),
          ),
          // Dotted Grid Canvas
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 250,
            child: CustomPaint(
              painter: _DottedGridPainter(),
            ),
          ),
        ],
      ),
    );
  }
}

// Custom Painter for the dotted gold pattern spanning the entire top area
class _DottedGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..style = PaintingStyle.fill;

    const double spacing = 12.0;
    const double radius = 1.2;

    // Draw a grid of dots across the entire canvas width
    for (double x = 0; x < size.width; x += spacing) {
      for (double y = 0; y < size.height; y += spacing) {
        // Vertical fade: fades out as it moves down (y increases)
        final double verticalFade = (1.0 - (y / size.height)).clamp(0.0, 1.0);
        
        // Curved dome/arch shape: calculated from a virtual center above the screen center
        final double dx = x - (size.width / 2);
        final double dy = y - (-120);
        final double distance = sqrt(dx * dx + dy * dy);
        
        // Radial fade boundary
        final double maxDistance = size.width * 0.95;
        final double radialFade = (1.0 - (distance / maxDistance)).clamp(0.0, 1.0);
        
        // Combine vertical and radial fades for organic curved transition
        final double opacity = (verticalFade * radialFade * 0.9).clamp(0.0, 1.0);

        if (opacity > 0.01) {
          paint.color = const Color(0xFFFFC400).withValues(alpha: opacity);
          canvas.drawCircle(Offset(x, y), radius, paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Reusable Circular translucent button for header controls
class _HeaderCircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;

  const _HeaderCircleButton({
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: const Color(0x2BFFFFFF), // Semi-transparent white
        shape: BoxShape.circle,
        border: Border.all(
          color: const Color(0x1AFFFFFF),
          width: 1.0,
        ),
      ),
      child: IconButton(
        icon: Icon(icon, color: Colors.white, size: 20),
        padding: EdgeInsets.zero,
        splashRadius: 21,
        onPressed: onPressed,
      ),
    );
  }
}
