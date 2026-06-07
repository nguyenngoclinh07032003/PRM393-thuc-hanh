import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather.dart';

// ─────────────────────────────────────────────
// SERVICE LAYER – Weather API
// Dùng 2 API miễn phí, không cần API key:
//   1. Open-Meteo  → thời tiết
//   2. Open-Meteo Geocoding → tìm kiếm thành phố
// ─────────────────────────────────────────────

class WeatherService {
  static const String _weatherBase = 'https://api.open-meteo.com/v1';
  static const String _geoBase = 'https://geocoding-api.open-meteo.com/v1';

  final http.Client _client;

  WeatherService({http.Client? client}) : _client = client ?? http.Client();

  // ── GEOCODING: Tìm kiếm thành phố theo tên ──────────────────

  /// Tìm kiếm địa điểm theo tên thành phố
  /// Trả về list các kết quả tìm được
  Future<List<GeoLocation>> searchCity(String query) async {
    if (query.trim().isEmpty) return [];

    final uri = Uri.parse('$_geoBase/search').replace(queryParameters: {
      'name': query.trim(),
      'count': '5',
      'language': 'en',
      'format': 'json',
    });

    final response = await _client
        .get(uri)
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception('Geocoding failed: ${response.statusCode}');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final results = json['results'] as List<dynamic>?;

    if (results == null || results.isEmpty) return [];

    return results
        .map((item) => GeoLocation.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  // ── WEATHER: Lấy thời tiết theo tọa độ ─────────────────────

  /// Lấy thời tiết hiện tại + hourly forecast 24h
  Future<WeatherData> fetchWeather({
    required double latitude,
    required double longitude,
    required String cityName,
    required String country,
  }) async {
    final uri = Uri.parse('$_weatherBase/forecast').replace(queryParameters: {
      'latitude': latitude.toString(),
      'longitude': longitude.toString(),
      // Current weather variables
      'current': [
        'temperature_2m',
        'apparent_temperature',
        'relative_humidity_2m',
        'precipitation',
        'weather_code',
        'wind_speed_10m',
        'is_day',
      ].join(','),
      // Hourly forecast variables (24 giờ)
      'hourly': [
        'temperature_2m',
        'weather_code',
        'precipitation',
      ].join(','),
      'forecast_days': '1',
      'timezone': 'auto',
    });

    final response = await _client
        .get(uri)
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception('Weather API error: ${response.statusCode}');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;

    // Parse current weather
    final current = CurrentWeather.fromJson(json);

    // Parse hourly forecast
    final hourly = json['hourly'] as Map<String, dynamic>;
    final times = hourly['time'] as List<dynamic>;
    final temps = hourly['temperature_2m'] as List<dynamic>;
    final codes = hourly['weather_code'] as List<dynamic>;
    final precips = hourly['precipitation'] as List<dynamic>;

    final forecasts = List.generate(
      times.length,
      (i) => HourlyForecast.fromJson(
        time: times[i] as String,
        temperature: (temps[i] as num).toDouble(),
        weatherCode: codes[i] as int,
        precipitation: (precips[i] as num).toDouble(),
      ),
    );

    return WeatherData(
      cityName: cityName,
      country: country,
      latitude: latitude,
      longitude: longitude,
      current: current,
      hourlyForecast: forecasts,
    );
  }
}
