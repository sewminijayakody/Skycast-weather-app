import 'package:dio/dio.dart';
import '../../../core/constants/api_constants.dart';
import '../models/weather_models.dart';

class WeatherApiService {
  final Dio _dio = Dio(BaseOptions(baseUrl: ApiConstants.baseUrl));

  Future<WeatherCurrent> getCurrentWeatherByCity(String city) async {
    try {
      final response = await _dio.get(
        '/weather',
        queryParameters: {
          'q': city,
          'appid': ApiConstants.apiKey,
          'units': ApiConstants.units,
        },
      );

      return WeatherCurrent.fromJson(response.data);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw Exception('City "$city" not found. Please check the spelling.');
      } else if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        throw Exception(
          'Connection timeout. Please check your internet and try again.',
        );
      } else if (e.response?.statusCode == 401 ||
          e.response?.statusCode == 403) {
        throw Exception('Authentication error. Please try again later.');
      } else {
        throw Exception('Failed to fetch weather data. Please try again.');
      }
    }
  }

  /// Fetch weather by latitude and longitude
  Future<WeatherCurrent> getCurrentWeatherByCoordinates(
    double latitude,
    double longitude,
  ) async {
    try {
      final response = await _dio.get(
        '/weather',
        queryParameters: {
          'lat': latitude,
          'lon': longitude,
          'appid': ApiConstants.apiKey,
          'units': ApiConstants.units,
        },
      );

      return WeatherCurrent.fromJson(response.data);
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        throw Exception(
          'Connection timeout. Please check your internet and try again.',
        );
      } else if (e.response?.statusCode == 401 ||
          e.response?.statusCode == 403) {
        throw Exception('Authentication error. Please try again later.');
      } else {
        throw Exception('Failed to fetch weather data. Please try again.');
      }
    }
  }

  /// Uses 5-day / 3-hour forecast endpoint and groups into days.
  /// Requires timezone offset to correctly convert UTC times to local times.
  Future<List<DailyForecast>> get7DayForecastByCity(
    String city, {
    int timezoneOffset = 0,
  }) async {
    final response = await _dio.get(
      '/forecast',
      queryParameters: {
        'q': city,
        'appid': ApiConstants.apiKey,
        'units': ApiConstants.units,
      },
    );

    final List list = response.data['list'] as List;

    final Map<String, List<Map<String, dynamic>>> grouped = {};

    for (final item in list) {
      final utcDateTime = DateTime.fromMillisecondsSinceEpoch(
        item['dt'] * 1000,
        isUtc: true,
      );
      // Apply the timezone offset from the city
      final localDateTime = utcDateTime.add(Duration(seconds: timezoneOffset));
      final key =
          '${localDateTime.year.toString().padLeft(4, '0')}-${localDateTime.month.toString().padLeft(2, '0')}-${localDateTime.day.toString().padLeft(2, '0')}';

      grouped.putIfAbsent(key, () => []);
      grouped[key]!.add(item as Map<String, dynamic>);
    }

    final List<DailyForecast> forecasts = [];

    grouped.forEach((key, items) {
      double minTemp = double.infinity;
      double maxTemp = double.negativeInfinity;
      String icon = items.first['weather'][0]['icon'];

      for (final item in items) {
        final temp = (item['main']['temp'] as num).toDouble();
        if (temp < minTemp) minTemp = temp;
        if (temp > maxTemp) maxTemp = temp;
      }

      final parts = key.split('-');
      final date = DateTime(
        int.parse(parts[0]),
        int.parse(parts[1]),
        int.parse(parts[2]),
      );

      forecasts.add(
        DailyForecast(
          date: date,
          minTemp: minTemp,
          maxTemp: maxTemp,
          icon: icon,
        ),
      );
    });

    forecasts.sort((a, b) => a.date.compareTo(b.date));
    return forecasts.take(5).toList();
  }
}
