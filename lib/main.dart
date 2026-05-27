import 'package:flutter/material.dart';
import 'features/onboarding/presentation/pages/onboarding_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Namra Sheta',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: const Color(0xFF388E3C),
        fontFamily: 'Roboto', // Modern system font fallback
        useMaterial3: true,
      ),
      home: const OnboardingPage(),
    );
  }
}
