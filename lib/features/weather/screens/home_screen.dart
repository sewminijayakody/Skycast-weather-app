import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../providers/weather_provider.dart';
import '../models/weather_models.dart';
import '../../../core/widgets/gradient_background.dart';
import '../../../core/widgets/app_bottom_nav.dart';
import 'city_search_screen.dart';
import 'forecast_screen.dart';

class HomeScreen extends StatelessWidget {
  static const routeName = '/home';

  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WeatherProvider>();
    final currentWeather = provider.current;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('SkyCast'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 0),
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            return GradientBackground(
              colors: _getGradientForWeather(currentWeather),
              imageAsset: null,
              child: Stack(
                children: [
                  SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 24,
                        ),
                        child: Column(
                          children: [
                            const SizedBox(height: 40),
                            const SizedBox(height: 20),
                            SizedBox(
                              height: constraints.maxHeight * 0.7,
                              child: PageView.builder(
                                itemCount: provider.favoriteCities.length,
                                controller: PageController(
                                  viewportFraction: 0.88,
                                  initialPage:
                                      provider.favoriteCities.contains(
                                        provider.selectedCity,
                                      )
                                      ? provider.favoriteCities.indexOf(
                                          provider.selectedCity,
                                        )
                                      : 0,
                                ),
                                onPageChanged: (index) {
                                  provider.changeSelectedCity(
                                    provider.favoriteCities[index],
                                  );
                                },
                                itemBuilder: (context, index) {
                                  final city = provider.favoriteCities[index];
                                  final isActive =
                                      city == provider.selectedCity;

                                  return AnimatedScale(
                                    duration: const Duration(milliseconds: 250),
                                    scale: isActive ? 1 : 0.93,
                                    child: _CityWeatherCard(city: city),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  Navigator.pushNamed(
                                    context,
                                    CitySearchScreen.routeName,
                                  );
                                },
                                icon: const Icon(
                                  Icons.add_location_alt_rounded,
                                ),
                                label: const Text('ADD CITY'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Weather Alert Overlay
                  if (provider.shouldShowAlert())
                    Positioned(
                      top: 80,
                      left: 16,
                      right: 16,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.red.withValues(alpha: 0.8),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.red, width: 1.5),
                        ),
                        child: Text(
                          provider.getAlertMessage(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            height: 1.4,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  List<Color> _getGradientForWeather(WeatherCurrent? current) {
    final desc = (current?.description ?? '').toLowerCase();
    final hour = current?.dateTime.hour ?? 12;
    // Night: 18:00 to 06:00 (6 PM to 6 AM)
    // Day: 06:00 to 18:00 (6 AM to 6 PM)
    final isNight = hour < 6 || hour >= 18;

    // Check for thunderstorm first
    if (desc.contains('thunder') || desc.contains('storm')) {
      return const [Color(0xFF1a1a2e), Color(0xFF16213e)]; // dark storm
    }

    // Rain/Drizzle
    if (desc.contains('rain') || desc.contains('drizzle')) {
      if (isNight) {
        return const [Color(0xFF0f1419), Color(0xFF1a1f2e)]; // dark rainy night
      }
      return const [Color(0xFF232526), Color(0xFF414345)]; // rainy day
    }

    // Snow
    if (desc.contains('snow')) {
      if (isNight) {
        return const [Color(0xFF4a5f8f), Color(0xFF7b9cc4)]; // dark snowy night
      }
      return const [Color(0xFF83A4D4), Color(0xFFB6FBFF)]; // snowy day
    }

    // Cloudy
    if (desc.contains('cloud') || desc.contains('overcast')) {
      if (isNight) {
        return const [
          Color(0xFF35495c),
          Color(0xFF546e7a),
        ]; // dark cloudy night
      }
      return const [Color(0xFF757F9A), Color(0xFFD7DDE8)]; // cloudy day
    }

    // Clear/Sunny
    if (isNight) {
      return const [Color(0xFF0a0e27), Color(0xFF1a1f3a)]; // dark night sky
    }
    return const [Color(0xFFFFA751), Color(0xFFFFE259)]; // sunny/clear day
  }
}

class _CityWeatherCard extends StatelessWidget {
  final String city;

  const _CityWeatherCard({required this.city});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WeatherProvider>();
    final current = provider.current;
    final forecast = provider.forecast;
    final formatter = DateFormat('EEEE\ndd/MM/yyyy');

    final isSelected = city == provider.selectedCity;
    final imageAsset = _getImageForWeather(current);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 24),
      color: Colors.white.withValues(alpha: 0.25),
      elevation: 0,
      child: Stack(
        children: [
          if (imageAsset != null)
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  imageAsset,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container();
                  },
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: provider.isLoading && isSelected
                ? const Center(child: CircularProgressIndicator())
                : SizedBox.expand(
                    child: Column(
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                            physics: const BouncingScrollPhysics(),
                            child: provider.error != null && isSelected
                                ? Text(
                                    provider.error!,
                                    style: const TextStyle(color: Colors.red),
                                  )
                                : Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const SizedBox(height: 8),
                                      Text(
                                        city,
                                        style: const TextStyle(
                                          fontSize: 22,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.black,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        current != null && isSelected
                                            ? '${current.temp.toStringAsFixed(0)}°'
                                                  '${provider.isCelsius ? "C" : "F"}'
                                            : '--°',
                                        style: const TextStyle(
                                          fontSize: 48,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        current != null && isSelected
                                            ? current.description
                                            : '',
                                        style: const TextStyle(
                                          fontSize: 16,
                                          color: Colors.black87,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      if (current != null && isSelected)
                                        Text(
                                          _getTimePeriod(current.dateTime),
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.black87,
                                          ),
                                        ),
                                      const SizedBox(height: 6),
                                      Text(
                                        current != null && isSelected
                                            ? '${formatter.format(current.dateTime)}\n${current.dateTime.hour.toString().padLeft(2, '0')}:${current.dateTime.minute.toString().padLeft(2, '0')}'
                                            : '',
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          color: Colors.black87,
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                    ],
                                  ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          height: 80,
                          child: isSelected
                              ? ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: forecast.length,
                                  separatorBuilder: (_, __) =>
                                      const SizedBox(width: 8),
                                  itemBuilder: (context, index) {
                                    final day = forecast[index];
                                    final dayLabel = DateFormat(
                                      'EEE',
                                    ).format(day.date);
                                    final dateLabel = DateFormat(
                                      'dd/MM',
                                    ).format(day.date);

                                    return GestureDetector(
                                      onTap: () {
                                        Navigator.pushNamed(
                                          context,
                                          ForecastScreen.routeName,
                                          arguments: day,
                                        );
                                      },
                                      child: Container(
                                        width: 72,
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withValues(
                                            alpha: 0.7,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                        ),
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceAround,
                                          children: [
                                            Text(
                                              dayLabel,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                color: Colors.black,
                                              ),
                                            ),
                                            Text(
                                              dateLabel,
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: Colors.black87,
                                              ),
                                            ),
                                            Text(
                                              '${day.maxTemp.toStringAsFixed(0)}° '
                                              '/ ${day.minTemp.toStringAsFixed(0)}°',
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: Colors.black87,
                                              ),
                                              textAlign: TextAlign.center,
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                )
                              : const SizedBox.shrink(),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  String? _getImageForWeather(WeatherCurrent? current) {
    final desc = (current?.description ?? '').toLowerCase();
    final hour = current?.dateTime.hour ?? 12;
    // Night: 18:00 to 06:00 (6 PM to 6 AM)
    // Day: 06:00 to 18:00 (6 AM to 6 PM)
    final isNight = hour < 6 || hour >= 18;

    if (isNight) {
      // Night conditions
      if (desc.contains('thunder') || desc.contains('storm')) {
        return 'assets/images/bg_night_thunderstorm.png';
      } else if (desc.contains('rain') || desc.contains('drizzle')) {
        return 'assets/images/bg_night_rainy.png';
      } else if (desc.contains('snow')) {
        return 'assets/images/bg_night_snowy.png';
      } else if (desc.contains('cloud') || desc.contains('overcast')) {
        return 'assets/images/bg_night_cloudy.png';
      } else {
        return 'assets/images/bg_night.png';
      }
    } else {
      // Day conditions
      if (desc.contains('thunder') || desc.contains('storm')) {
        return 'assets/images/bg_thunderstorm.png';
      } else if (desc.contains('rain') || desc.contains('drizzle')) {
        return 'assets/images/bg_rainy.png';
      } else if (desc.contains('snow')) {
        return 'assets/images/bg_snowy.png';
      } else if (desc.contains('cloud') || desc.contains('overcast')) {
        return 'assets/images/bg_cloudy.png';
      } else {
        return 'assets/images/bg_sunny.png';
      }
    }
  }

  String _getTimePeriod(DateTime dateTime) {
    final hour = dateTime.hour;

    if (hour >= 5 && hour < 12) {
      return '🌅 Morning';
    } else if (hour >= 12 && hour < 17) {
      return '☀️ Afternoon';
    } else if (hour >= 17 && hour < 21) {
      return '🌆 Evening';
    } else {
      return '🌙 Night';
    }
  }
}
