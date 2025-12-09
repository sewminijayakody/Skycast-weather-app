import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'features/weather/providers/weather_provider.dart';
import 'features/weather/screens/splash_screen.dart';
import 'features/weather/screens/home_screen.dart';
import 'features/weather/screens/city_search_screen.dart';
import 'features/weather/screens/forecast_screen.dart';
import 'features/weather/screens/favorites_screen.dart';
import 'features/weather/screens/settings_screen.dart';

void main() {
  runApp(const SkyCastApp());
}

class SkyCastApp extends StatelessWidget {
  const SkyCastApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => WeatherProvider(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'SkyCast',
        theme: AppTheme.lightTheme,
        initialRoute: SplashScreen.routeName,
        routes: {
          SplashScreen.routeName: (_) => const SplashScreen(),
          HomeScreen.routeName: (_) => const HomeScreen(),
          CitySearchScreen.routeName: (_) => const CitySearchScreen(),
          ForecastScreen.routeName: (_) => const ForecastScreen(),
          FavoritesScreen.routeName: (_) => const FavoritesScreen(),
          SettingsScreen.routeName: (_) => const SettingsScreen(),
        },
      ),
    );
  }
}
