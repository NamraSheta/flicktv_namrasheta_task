import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Dark gradients for main background
  static const Color backgroundStart = Color(0xFF0F100D);
  static const Color backgroundEnd = Color(0xFF070707);
  static const Color radialGlowColor = Color(0x2A73631A); // Amber/gold subtle radial glow

  // Core accent colors
  static const Color blinkitGreen = Color(0xFF388E3C); // Vibrant green for button
  static const Color blinkitGreenLight = Color(0xFF4CAF50); // Light green glow/border
  
  // Card styling colors
  static const Color cardBackground = Color(0x1BFFFFFF); // Translucent white for glassmorphism
  static const Color cardBackgroundSolid = Color(0xFF1E1F1D); // Solid fallback card color
  static const Color cardBorder = Color(0x10FFFFFF); // Soft white border
  
  // Text colors
  static const Color textPrimary = Colors.white;
  static const Color textSecondary = Color(0xFF9E9E9E);
  static const Color textTertiary = Color(0xFF6E6E6E);

  // Confetti colors
  static const List<Color> confettiColors = [
    Color(0xFF2196F3), // Blue
    Color(0xFFFFEB3B), // Yellow
    Color(0xFF4CAF50), // Green
    Color(0xFFE91E63), // Pink
    Color(0xFFFF9800), // Orange
    Color(0xFF9C27B0), // Purple
  ];
}
