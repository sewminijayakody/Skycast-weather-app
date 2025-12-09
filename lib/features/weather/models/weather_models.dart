class WeatherCurrent {
  final String cityName;
  final String countryCode; // ISO 3166 country code (e.g., "JP", "US")
  final double temp;
  final String description;
  final String icon;
  final DateTime dateTime;
  final int timezoneOffset; // offset in seconds from UTC
  final int severity; // 0=mild, 1=moderate, 2=severe (for alerts)

  WeatherCurrent({
    required this.cityName,
    required this.countryCode,
    required this.temp,
    required this.description,
    required this.icon,
    required this.dateTime,
    required this.timezoneOffset,
    this.severity = 0,
  });

  factory WeatherCurrent.fromJson(Map<String, dynamic> json) {
    // OpenWeatherMap returns 'timezone' as seconds offset from UTC
    final timezoneOffset = json['timezone'] as int? ?? 0;

    // Get current UTC time (now)
    final utcNow = DateTime.now().toUtc();

    // Convert to local time by applying timezone offset
    // The timezone offset from OpenWeatherMap is in seconds
    final localDateTime = utcNow.add(Duration(seconds: timezoneOffset));

    // Determine weather severity
    final description = json['weather'][0]['description'] as String? ?? '';
    int severity = 0;
    if (description.contains('thunder') || description.contains('storm')) {
      severity = 3; // Severe Thunderstorm
    } else if (description.contains('rain') ||
        description.contains('drizzle')) {
      severity = 2; // Rain/Drizzle alert
    } else if (description.contains('snow')) {
      severity = 2; // Snow alert
    }

    return WeatherCurrent(
      cityName: json['name'] ?? '',
      countryCode: json['sys']['country'] ?? 'Unknown',
      temp: (json['main']['temp'] as num).toDouble(),
      description: description,
      icon: json['weather'][0]['icon'],
      dateTime: localDateTime,
      timezoneOffset: timezoneOffset,
      severity: severity,
    );
  }
}

class DailyForecast {
  final DateTime date;
  final double minTemp;
  final double maxTemp;
  final String icon;

  DailyForecast({
    required this.date,
    required this.minTemp,
    required this.maxTemp,
    required this.icon,
  });
}
