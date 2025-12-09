import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/weather_provider.dart';
import '../../../core/widgets/gradient_background.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  static const routeName = '/';

  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Schedule after first frame to avoid setState during build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeApp();
    });
  }

  Future<void> _initializeApp() async {
    // Get the weather provider
    final provider = context.read<WeatherProvider>();

    // Try to get weather by device location
    try {
      await provider.fetchWeatherByDeviceLocation();
    } catch (e) {
      debugPrint('Location detection error: $e');
    }

    // Ensure minimum splash screen duration (2 seconds)
    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      Navigator.pushReplacementNamed(context, HomeScreen.routeName);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GradientBackground(
        colors: const [Color(0xFF4F46E5), Color(0xFF22D3EE)],
        imageAsset: 'assets/images/bg_sunny.png',
        child: Center(
          child: Text(
            'SkyCast',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
        ),
      ),
    );
  }
}
