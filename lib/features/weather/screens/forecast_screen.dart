import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/weather_models.dart';
import '../../../core/widgets/gradient_background.dart';

class ForecastScreen extends StatelessWidget {
  static const routeName = '/forecast';

  const ForecastScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final DailyForecast forecast =
        ModalRoute.of(context)!.settings.arguments as DailyForecast;

    final dateStr = DateFormat('EEEE, dd MMM yyyy').format(forecast.date);
    final forecastImage = _getImageForForecast(forecast);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Forecast'),
        backgroundColor: Colors.transparent,
      ),
      extendBodyBehindAppBar: true,
      body: GradientBackground(
        colors: const [Color(0xFF4F46E5), Color(0xFF22D3EE)],
        imageAsset: forecastImage,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, kToolbarHeight + 32, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                dateStr,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              Text(
                '${forecast.maxTemp.toStringAsFixed(0)}°',
                style: const TextStyle(
                  fontSize: 64,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Max: ${forecast.maxTemp.toStringAsFixed(1)}°   '
                'Min: ${forecast.minTemp.toStringAsFixed(1)}°',
                style: const TextStyle(fontSize: 16, color: Colors.black87),
              ),
              const SizedBox(height: 48),
              const Text(
                'Temperature Trend',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Column(
                    children: [
                      const Text(
                        'Minimum',
                        style: TextStyle(color: Colors.black87, fontSize: 14),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: 60,
                        height: 100,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [
                              Colors.blue.shade400,
                              Colors.blue.shade200,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: Text(
                            '${forecast.minTemp.toStringAsFixed(0)}°',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Column(
                    children: [
                      const Text(
                        'Maximum',
                        style: TextStyle(color: Colors.black87, fontSize: 14),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: 60,
                        height: 150,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [
                              Colors.orange.shade400,
                              Colors.orange.shade200,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: Text(
                            '${forecast.maxTemp.toStringAsFixed(0)}°',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 48),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.black12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Daily Summary',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _generateWeatherSummary(forecast),
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black87,
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _generateWeatherSummary(DailyForecast forecast) {
    final tempDiff = forecast.maxTemp - forecast.minTemp;
    final avgTemp = (forecast.maxTemp + forecast.minTemp) / 2;

    String tempDescription;
    if (avgTemp < 0) {
      tempDescription = 'extremely cold';
    } else if (avgTemp < 10) {
      tempDescription = 'very cold';
    } else if (avgTemp < 15) {
      tempDescription = 'cold';
    } else if (avgTemp < 20) {
      tempDescription = 'cool';
    } else if (avgTemp < 25) {
      tempDescription = 'comfortable';
    } else if (avgTemp < 30) {
      tempDescription = 'warm';
    } else {
      tempDescription = 'very hot';
    }

    String variability;
    if (tempDiff < 5) {
      variability = 'minimal temperature variation';
    } else if (tempDiff < 10) {
      variability = 'moderate temperature variation';
    } else {
      variability = 'significant temperature variation';
    }

    return 'Expect a $tempDescription day with $variability throughout. '
        'The temperature will range from ${forecast.minTemp.toStringAsFixed(1)}° '
        'to ${forecast.maxTemp.toStringAsFixed(1)}°. '
        'Plan your activities accordingly and dress in layers to adapt to temperature changes.';
  }

  String _getImageForForecast(DailyForecast forecast) {
    final desc = forecast.icon.toLowerCase();

    if (desc.contains('09') || desc.contains('10')) {
      // Rain codes
      return 'assets/images/forecast_rainy.png';
    } else if (desc.contains('11')) {
      // Thunderstorm
      return 'assets/images/forecast_thunderstorm.png';
    } else if (desc.contains('13')) {
      // Snow
      return 'assets/images/forecast_snowy.png';
    } else if (desc.contains('04') || desc.contains('05')) {
      // Cloudy
      return 'assets/images/forecast_cloudy.png';
    } else {
      // Clear/Sunny (01, 02, 03)
      return 'assets/images/forecast_sunny.png';
    }
  }
}
